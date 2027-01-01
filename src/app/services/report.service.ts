import { Injectable } from '@angular/core';
import { HttpClient, HttpParams } from '@angular/common/http';
import { Observable } from 'rxjs';

@Injectable({ providedIn: 'root' })
export class ReportService {
  private apiUrl = '/api/reports';
  constructor(private http: HttpClient) {}

  getDashboardStats(): Observable<any> {
    return this.http.get<any>(`${this.apiUrl}/dashboard-stats`);
  }

  getDaybook(filters?: { from?: string; to?: string; type?: string }): Observable<any> {
    let params = new HttpParams();
    if (filters?.from) params = params.set('from', filters.from);
    if (filters?.to) params = params.set('to', filters.to);
    if (filters?.type) params = params.set('type', filters.type);
    return this.http.get<any>(`${this.apiUrl}/daybook`, { params });
  }

  getLedger(accountId: number, from?: string, to?: string): Observable<any> {
    let params = new HttpParams().set('accountId', String(accountId));
    if (from) params = params.set('from', from);
    if (to) params = params.set('to', to);
    return this.http.get<any>(`${this.apiUrl}/ledger`, { params });
  }

  getTrialBalance(from?: string, to?: string): Observable<any> {
    let params = new HttpParams();
    if (from) params = params.set('from', from);
    if (to) params = params.set('to', to);
    return this.http.get<any>(`${this.apiUrl}/trial-balance`, { params });
  }

  getTradingAccount(from?: string, to?: string): Observable<any> {
    let params = new HttpParams();
    if (from) params = params.set('from', from);
    if (to) params = params.set('to', to);
    return this.http.get<any>(`${this.apiUrl}/trading-account`, { params });
  }

  getProfitLoss(from?: string, to?: string): Observable<any> {
    let params = new HttpParams();
    if (from) params = params.set('from', from);
    if (to) params = params.set('to', to);
    return this.http.get<any>(`${this.apiUrl}/profit-loss`, { params });
  }

  getBalanceSheet(filters?: string | { from?: string; to?: string; asOf?: string }): Observable<any> {
    let params = new HttpParams();
    if (typeof filters === 'string') {
      if (filters) params = params.set('asOf', filters);
    } else if (filters) {
      if (filters.from) params = params.set('from', filters.from);
      if (filters.to) params = params.set('to', filters.to);
      if (filters.asOf) params = params.set('asOf', filters.asOf);
    }
    return this.http.get<any>(`${this.apiUrl}/balance-sheet`, { params });
  }

  getStockSummary(from?: string, to?: string): Observable<any> {
    let params = new HttpParams();
    if (from) params = params.set('from', from);
    if (to) params = params.set('to', to);
    return this.http.get<any>(`${this.apiUrl}/stock-summary`, { params });
  }
}
