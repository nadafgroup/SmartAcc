import { Injectable, inject } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { BehaviorSubject, Observable, of } from 'rxjs';
import { tap, catchError, map } from 'rxjs/operators';

export interface FinancialYear {
  FinancialYearID?: number;
  FirmID: number;
  FirmName?: string;
  YearCode: string;
  YearName: string;
  StartDate: string;
  EndDate: string;
  IsCurrent: boolean;
  IsActive: boolean;
  Remarks?: string;
  CreatedBy?: string;
  CreatedDate?: string;
  ModifiedDate?: string;
}

export interface FinancialYearDateRange {
  fromDate: string;
  toDate: string;
  today: string;
  yearCode: string;
  label: string;
}

@Injectable({
  providedIn: 'root'
})
export class FinancialYearService {
  private http = inject(HttpClient);
  private apiUrl = '/api/financial-years';
  private storageKey = 'biznex_selected_fy_code';

  private allYearsSubject = new BehaviorSubject<FinancialYear[]>([]);
  allYears$ = this.allYearsSubject.asObservable();

  private activeYearSubject = new BehaviorSubject<FinancialYear | null>(null);
  activeYear$ = this.activeYearSubject.asObservable();

  private loaded = false;

  getAll(): Observable<any> {
    return this.http.get<any>(this.apiUrl);
  }

  getById(id: number): Observable<any> {
    return this.http.get<any>(`${this.apiUrl}/${id}`);
  }

  getByFirmId(firmId: number): Observable<any> {
    return this.http.get<any>(`${this.apiUrl}/firm/${firmId}`);
  }

  getCurrentByFirmId(firmId: number): Observable<any> {
    return this.http.get<any>(`${this.apiUrl}/current/${firmId}`);
  }

  getFirmsDropdown(): Observable<any> {
    return this.http.get<any>(`${this.apiUrl}/firms/dropdown`);
  }

  create(data: FinancialYear): Observable<any> {
    return this.http.post<any>(this.apiUrl, data);
  }

  update(id: number, data: FinancialYear): Observable<any> {
    return this.http.put<any>(`${this.apiUrl}/${id}`, data);
  }

  delete(id: number): Observable<any> {
    return this.http.delete<any>(`${this.apiUrl}/${id}`);
  }

  confirm(id: number): Observable<any> {
    return this.http.put<any>(`${this.apiUrl}/${id}/confirm`, {});
  }

  // ---- Shared Active Financial Year State ----

  setFinancialYears(list: FinancialYear[], preferredCode?: string | null): void {
    this.loaded = true;
    const valid = Array.isArray(list) ? list : [];
    this.allYearsSubject.next(valid);

    if (valid.length === 0) {
      this.activeYearSubject.next(null);
      return;
    }

    const savedCode = preferredCode || this.readSavedYearCode();
    const matchByCode = savedCode
      ? valid.find(fy => (fy.YearCode || fy.YearName) === savedCode)
      : undefined;
    const current = valid.find(fy => fy.IsCurrent);
    const chosen = matchByCode || current || valid[0];
    this.setActiveYear(chosen);
  }

  setActiveYear(fy: FinancialYear | null): void {
    if (fy) {
      const code = fy.YearCode || fy.YearName;
      if (code) {
        try { localStorage.setItem(this.storageKey, code); } catch {}
      }
    }
    this.activeYearSubject.next(fy);
  }

  getActiveYear(): FinancialYear | null {
    return this.activeYearSubject.value;
  }

  getActiveYearCode(): string {
    const fy = this.activeYearSubject.value;
    if (fy) return fy.YearCode || fy.YearName;
    return this.readSavedYearCode() || this.computeFallbackRange().yearCode;
  }

  ensureLoaded(): Observable<FinancialYear | null> {
    if (this.loaded) {
      return of(this.activeYearSubject.value);
    }
    return this.getAll().pipe(
      tap((res: any) => {
        const list = Array.isArray(res) ? res : (res?.data || []);
        this.setFinancialYears(list);
      }),
      map(() => this.activeYearSubject.value),
      catchError(() => of(null))
    );
  }

  getTodayDate(): string {
    const d = new Date();
    const yyyy = d.getFullYear();
    const mm = String(d.getMonth() + 1).padStart(2, '0');
    const dd = String(d.getDate()).padStart(2, '0');
    return `${yyyy}-${mm}-${dd}`;
  }

  normalizeDate(val: any): string {
    if (!val) return '';
    const s = String(val);
    const match = s.match(/^(\d{4}-\d{2}-\d{2})/);
    if (match) return match[1];
    const d = new Date(val);
    if (isNaN(d.getTime())) return '';
    const yyyy = d.getFullYear();
    const mm = String(d.getMonth() + 1).padStart(2, '0');
    const dd = String(d.getDate()).padStart(2, '0');
    return `${yyyy}-${mm}-${dd}`;
  }

  getActiveDateRange(fallbackCode?: string): FinancialYearDateRange {
    const fy = this.activeYearSubject.value;
    const today = this.getTodayDate();
    if (fy) {
      const fromDate = this.normalizeDate(fy.StartDate);
      const toDate = this.normalizeDate(fy.EndDate);
      if (fromDate && toDate) {
        const yearCode = fy.YearCode || fy.YearName || `${fromDate.slice(0, 4)}${toDate.slice(0, 4)}`;
        return {
          fromDate,
          toDate,
          today,
          yearCode,
          label: this.formatFyLabel(fromDate, toDate, yearCode)
        };
      }
    }
    const fb = this.computeFallbackRange(fy?.YearCode || fallbackCode || this.readSavedYearCode() || undefined);
    return { ...fb, today };
  }

  private formatFyLabel(fromDate: string, toDate: string, yearCode: string): string {
    if (fromDate && toDate) {
      return `FY ${fromDate.slice(0, 4)}-${toDate.slice(2, 4)}`;
    }
    if (/^\d{8}$/.test(yearCode)) {
      return `FY ${yearCode.slice(0, 4)}-${yearCode.slice(6, 8)}`;
    }
    return yearCode ? `FY ${yearCode}` : 'Current FY';
  }

  private computeFallbackRange(code?: string): { fromDate: string; toDate: string; yearCode: string; label: string } {
    if (code && /^\d{8}$/.test(code)) {
      const y1 = code.slice(0, 4);
      const y2 = code.slice(4, 8);
      return {
        fromDate: `${y1}-04-01`,
        toDate: `${y2}-03-31`,
        yearCode: code,
        label: `FY ${y1}-${y2.slice(2)}`
      };
    }
    const now = new Date();
    const year = now.getFullYear();
    const month = now.getMonth(); // 0 = Jan, 3 = Apr
    const startYear = month >= 3 ? year : year - 1;
    const endYear = startYear + 1;
    return {
      fromDate: `${startYear}-04-01`,
      toDate: `${endYear}-03-31`,
      yearCode: `${startYear}${endYear}`,
      label: `FY ${startYear}-${String(endYear).slice(2)}`
    };
  }

  private readSavedYearCode(): string | null {
    try {
      return localStorage.getItem(this.storageKey);
    } catch {
      return null;
    }
  }
}
