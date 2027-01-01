import { Injectable } from '@angular/core';
import { HttpClient, HttpParams } from '@angular/common/http';
import { Observable } from 'rxjs';

@Injectable({ providedIn: 'root' })
export class VoucherService {
  private apiUrl = '/api/vouchers';
  constructor(private http: HttpClient) {}

  getAll(filters?: { type?: string; from?: string; to?: string }): Observable<any> {
    let params = new HttpParams();
    if (filters?.type) params = params.set('type', filters.type);
    if (filters?.from) params = params.set('from', filters.from);
    if (filters?.to) params = params.set('to', filters.to);
    return this.http.get<any>(this.apiUrl, { params });
  }

  getById(id: number): Observable<any> { return this.http.get<any>(`${this.apiUrl}/${id}`); }
  getNextNo(type: string): Observable<any> { return this.http.get<any>(`${this.apiUrl}/next-no/${type}`); }
  create(data: any): Observable<any> { return this.http.post<any>(this.apiUrl, data); }
  update(id: number, data: any): Observable<any> { return this.http.put<any>(`${this.apiUrl}/${id}`, data); }
  delete(id: number): Observable<any> { return this.http.delete<any>(`${this.apiUrl}/${id}`); }
}
