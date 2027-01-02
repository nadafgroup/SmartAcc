import { Injectable } from '@angular/core';
import { HttpClient, HttpParams } from '@angular/common/http';
import { Observable } from 'rxjs';

@Injectable({ providedIn: 'root' })
export class ProductCatalogService {
  constructor(private http: HttpClient) {}

  // HSN / SAC Master
  getHsnAll(): Observable<any> { return this.http.get<any>('/api/hsn-master'); }
  createHsn(d: any): Observable<any> { return this.http.post<any>('/api/hsn-master', d); }
  updateHsn(id: number, d: any): Observable<any> { return this.http.put<any>(`/api/hsn-master/${id}`, d); }
  deleteHsn(id: number): Observable<any> { return this.http.delete<any>(`/api/hsn-master/${id}`); }

  // Manufacturers
  getMfgAll(): Observable<any> { return this.http.get<any>('/api/manufacturers'); }
  createMfg(d: any): Observable<any> { return this.http.post<any>('/api/manufacturers', d); }
  updateMfg(id: number, d: any): Observable<any> { return this.http.put<any>(`/api/manufacturers/${id}`, d); }
  deleteMfg(id: number): Observable<any> { return this.http.delete<any>(`/api/manufacturers/${id}`); }

  // Technical / Content
  getTechAll(): Observable<any> { return this.http.get<any>('/api/product-technicals'); }
  createTech(d: any): Observable<any> { return this.http.post<any>('/api/product-technicals', d); }
  updateTech(id: number, d: any): Observable<any> { return this.http.put<any>(`/api/product-technicals/${id}`, d); }
  deleteTech(id: number): Observable<any> { return this.http.delete<any>(`/api/product-technicals/${id}`); }

  // Product Groups
  getGroupsAll(): Observable<any> { return this.http.get<any>('/api/product-groups'); }
  createGroup(d: any): Observable<any> { return this.http.post<any>('/api/product-groups', d); }
  updateGroup(id: number, d: any): Observable<any> { return this.http.put<any>(`/api/product-groups/${id}`, d); }
  deleteGroup(id: number): Observable<any> { return this.http.delete<any>(`/api/product-groups/${id}`); }

  // Product Titles + Bulk Title-Wise HSN Update
  getTitlesAll(): Observable<any> { return this.http.get<any>('/api/product-titles'); }
  createTitle(d: any): Observable<any> { return this.http.post<any>('/api/product-titles', d); }
  updateTitle(id: number, d: any): Observable<any> { return this.http.put<any>(`/api/product-titles/${id}`, d); }
  deleteTitle(id: number): Observable<any> { return this.http.delete<any>(`/api/product-titles/${id}`); }
  bulkUpdateTitleHsn(updates: Array<{ TitleID: number; HSNCode: string }>): Observable<any> {
    return this.http.post<any>('/api/product-titles/bulk-hsn', { updates });
  }

  // Item-Wise GST Rate Update
  getGstRates(from: string, gstUnderReg: string, groupId?: number | string | null): Observable<any> {
    let params = new HttpParams().set('gstUnderReg', gstUnderReg || 'Regular');
    if (from) params = params.set('from', from);
    if (groupId) params = params.set('groupId', String(groupId));
    return this.http.get<any>('/api/product-gst-rates', { params });
  }
  bulkUpdateGstRates(payload: { effectiveDate: string; gstUnderReg: string; rows: any[] }): Observable<any> {
    return this.http.post<any>('/api/product-gst-rates/bulk', payload);
  }
}
