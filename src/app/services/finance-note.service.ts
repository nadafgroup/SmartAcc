import { Injectable } from '@angular/core';
import { HttpClient, HttpParams } from '@angular/common/http';
import { Observable } from 'rxjs';

@Injectable({ providedIn: 'root' })
export class FinanceNoteService {
  private apiUrl = '/api/finance-notes';

  constructor(private http: HttpClient) {}

  getNextNo(noteType: 'CreditNote' | 'DebitNote'): Observable<any> {
    return this.http.get<any>(`${this.apiUrl}/next-no/${noteType}`);
  }

  getAll(noteType?: 'CreditNote' | 'DebitNote'): Observable<any> {
    let params = new HttpParams();
    if (noteType) params = params.set('type', noteType);
    return this.http.get<any>(this.apiUrl, { params });
  }

  getById(id: number): Observable<any> {
    return this.http.get<any>(`${this.apiUrl}/${id}`);
  }

  create(data: any): Observable<any> {
    return this.http.post<any>(this.apiUrl, data);
  }

  update(id: number, data: any): Observable<any> {
    return this.http.put<any>(`${this.apiUrl}/${id}`, data);
  }

  delete(id: number): Observable<any> {
    return this.http.delete<any>(`${this.apiUrl}/${id}`);
  }
}
