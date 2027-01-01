import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable } from 'rxjs';

export interface Unit {
  UnitID?: number;
  UnitCode: string;
  UnitName: string;
  DecimalPlaces: number;
  IsActive: boolean;
  Remarks?: string;
}

@Injectable({ providedIn: 'root' })
export class UnitService {
  private apiUrl = '/api/units';
  constructor(private http: HttpClient) {}
  getAll(): Observable<any> { return this.http.get<any>(this.apiUrl); }
  create(data: Unit): Observable<any> { return this.http.post<any>(this.apiUrl, data); }
  update(id: number, data: Unit): Observable<any> { return this.http.put<any>(`${this.apiUrl}/${id}`, data); }
  delete(id: number): Observable<any> { return this.http.delete<any>(`${this.apiUrl}/${id}`); }
}
