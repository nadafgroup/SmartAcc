import { Injectable } from '@angular/core';
import { HttpClient, HttpParams } from '@angular/common/http';
import { Observable } from 'rxjs';

@Injectable({ providedIn: 'root' })
export class BranchTradeService {
  constructor(private http: HttpClient) {}

  // Branch Sales (Dispatch OUT)
  getSales(): Observable<any> { return this.http.get<any>('/api/branch-sales'); }
  getSaleById(id: number): Observable<any> { return this.http.get<any>(`/api/branch-sales/${id}`); }
  getNextSaleNo(): Observable<any> { return this.http.get<any>('/api/branch-sales/next-no'); }
  getPendingSaleItems(fromBranchId?: number | string): Observable<any> {
    let params = new HttpParams();
    if (fromBranchId) params = params.set('fromBranchId', String(fromBranchId));
    return this.http.get<any>('/api/branch-sales/pending-items', { params });
  }
  createSale(data: any): Observable<any> { return this.http.post<any>('/api/branch-sales', data); }
  updateSale(id: number, data: any): Observable<any> { return this.http.put<any>(`/api/branch-sales/${id}`, data); }
  deleteSale(id: number): Observable<any> { return this.http.delete<any>(`/api/branch-sales/${id}`); }

  // Branch Purchases (Receive IN)
  getPurchases(): Observable<any> { return this.http.get<any>('/api/branch-purchases'); }
  getPurchaseById(id: number): Observable<any> { return this.http.get<any>(`/api/branch-purchases/${id}`); }
  getNextPurchaseNo(): Observable<any> { return this.http.get<any>('/api/branch-purchases/next-no'); }
  createPurchase(data: any): Observable<any> { return this.http.post<any>('/api/branch-purchases', data); }
  updatePurchase(id: number, data: any): Observable<any> { return this.http.put<any>(`/api/branch-purchases/${id}`, data); }
  deletePurchase(id: number): Observable<any> { return this.http.delete<any>(`/api/branch-purchases/${id}`); }
}
