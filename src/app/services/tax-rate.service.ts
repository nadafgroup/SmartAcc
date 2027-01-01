import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable } from 'rxjs';

export interface TaxRate {
  TaxID?: number;
  TaxCode: string;
  TaxName: string;
  RatePercent: number;
  CGSTPercent: number;
  SGSTPercent: number;
  IGSTPercent: number;
  IsActive: boolean;
  Remarks?: string;
}

@Injectable({ providedIn: 'root' })
export class TaxRateService {
  private apiUrl = '/api/tax-rates';
  constructor(private http: HttpClient) {}
  getAll(): Observable<any> { return this.http.get<any>(this.apiUrl); }
  create(data: TaxRate): Observable<any> { return this.http.post<any>(this.apiUrl, data); }
  update(id: number, data: TaxRate): Observable<any> { return this.http.put<any>(`${this.apiUrl}/${id}`, data); }
  delete(id: number): Observable<any> { return this.http.delete<any>(`${this.apiUrl}/${id}`); }
}
