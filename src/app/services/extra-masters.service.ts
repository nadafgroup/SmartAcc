import { Injectable } from '@angular/core';
import { HttpClient, HttpParams } from '@angular/common/http';
import { Observable } from 'rxjs';

@Injectable({ providedIn: 'root' })
export class ExtraMastersService {
  constructor(private http: HttpClient) {}

  // Godowns
  getGodowns(): Observable<any> { return this.http.get<any>('/api/godowns'); }
  createGodown(d: any): Observable<any> { return this.http.post<any>('/api/godowns', d); }
  updateGodown(id: number, d: any): Observable<any> { return this.http.put<any>(`/api/godowns/${id}`, d); }
  deleteGodown(id: number): Observable<any> { return this.http.delete<any>(`/api/godowns/${id}`); }

  // Departments
  getDepartments(): Observable<any> { return this.http.get<any>('/api/departments'); }
  createDepartment(d: any): Observable<any> { return this.http.post<any>('/api/departments', d); }
  updateDepartment(id: number, d: any): Observable<any> { return this.http.put<any>(`/api/departments/${id}`, d); }
  deleteDepartment(id: number): Observable<any> { return this.http.delete<any>(`/api/departments/${id}`); }

  // Product Openings
  getProductOpenings(filters: { groupId?: any; departmentId?: any; godownId?: any; search?: string } = {}): Observable<any> {
    let params = new HttpParams();
    if (filters.groupId) params = params.set('groupId', String(filters.groupId));
    if (filters.departmentId) params = params.set('departmentId', String(filters.departmentId));
    if (filters.godownId) params = params.set('godownId', String(filters.godownId));
    if (filters.search) params = params.set('search', filters.search);
    return this.http.get<any>('/api/product-openings', { params });
  }
  createProductOpening(d: any): Observable<any> { return this.http.post<any>('/api/product-openings', d); }
  updateProductOpening(id: number, d: any): Observable<any> { return this.http.put<any>(`/api/product-openings/${id}`, d); }
  deleteProductOpening(id: number): Observable<any> { return this.http.delete<any>(`/api/product-openings/${id}`); }

  // Transports
  getTransports(): Observable<any> { return this.http.get<any>('/api/transports'); }
  createTransport(d: any): Observable<any> { return this.http.post<any>('/api/transports', d); }
  updateTransport(id: number, d: any): Observable<any> { return this.http.put<any>(`/api/transports/${id}`, d); }
  deleteTransport(id: number): Observable<any> { return this.http.delete<any>(`/api/transports/${id}`); }

  // Narrations
  getNarrations(): Observable<any> { return this.http.get<any>('/api/narrations'); }
  createNarration(d: any): Observable<any> { return this.http.post<any>('/api/narrations', d); }
  updateNarration(id: number, d: any): Observable<any> { return this.http.put<any>(`/api/narrations/${id}`, d); }
  deleteNarration(id: number): Observable<any> { return this.http.delete<any>(`/api/narrations/${id}`); }

  // Price List Update
  getPriceList(mfgId?: number | string | null): Observable<any> {
    let params = new HttpParams();
    if (mfgId) params = params.set('mfgId', String(mfgId));
    return this.http.get<any>('/api/price-list', { params });
  }
  bulkUpdatePriceList(rows: any[]): Observable<any> { return this.http.post<any>('/api/price-list/bulk', { rows }); }
}
