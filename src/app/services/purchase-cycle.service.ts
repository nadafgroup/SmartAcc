import { Injectable } from '@angular/core';
import { HttpClient, HttpParams } from '@angular/common/http';
import { Observable } from 'rxjs';

@Injectable({ providedIn: 'root' })
export class PurchaseCycleService {
  constructor(private http: HttpClient) {}

  getGodowns(): Observable<any> { return this.http.get<any>('/api/godowns'); }

  // Purchase Orders
  getPOs(): Observable<any> { return this.http.get<any>('/api/purchase-orders'); }
  getPOById(id: number): Observable<any> { return this.http.get<any>(`/api/purchase-orders/${id}`); }
  getNextPONo(): Observable<any> { return this.http.get<any>('/api/purchase-orders/next-no'); }
  getPendingPOItems(supplierId?: number | string): Observable<any> {
    let params = new HttpParams();
    if (supplierId) params = params.set('supplierId', String(supplierId));
    return this.http.get<any>('/api/purchase-orders/pending-items', { params });
  }
  createPO(data: any): Observable<any> { return this.http.post<any>('/api/purchase-orders', data); }
  updatePO(id: number, data: any): Observable<any> { return this.http.put<any>(`/api/purchase-orders/${id}`, data); }
  deletePO(id: number): Observable<any> { return this.http.delete<any>(`/api/purchase-orders/${id}`); }

  // Purchase Inwards / GRN
  getInwards(): Observable<any> { return this.http.get<any>('/api/purchase-inwards'); }
  getInwardById(id: number): Observable<any> { return this.http.get<any>(`/api/purchase-inwards/${id}`); }
  getNextInwardNo(): Observable<any> { return this.http.get<any>('/api/purchase-inwards/next-no'); }
  getPendingInwardItems(supplierId?: number | string): Observable<any> {
    let params = new HttpParams();
    if (supplierId) params = params.set('supplierId', String(supplierId));
    return this.http.get<any>('/api/purchase-inwards/pending-items', { params });
  }
  createInward(data: any): Observable<any> { return this.http.post<any>('/api/purchase-inwards', data); }
  updateInward(id: number, data: any): Observable<any> { return this.http.put<any>(`/api/purchase-inwards/${id}`, data); }
  deleteInward(id: number): Observable<any> { return this.http.delete<any>(`/api/purchase-inwards/${id}`); }

  // Purchase Returns / Debit Note
  getReturns(): Observable<any> { return this.http.get<any>('/api/purchase-returns'); }
  getReturnById(id: number): Observable<any> { return this.http.get<any>(`/api/purchase-returns/${id}`); }
  getNextReturnNo(): Observable<any> { return this.http.get<any>('/api/purchase-returns/next-no'); }
  createReturn(data: any): Observable<any> { return this.http.post<any>('/api/purchase-returns', data); }
  updateReturn(id: number, data: any): Observable<any> { return this.http.put<any>(`/api/purchase-returns/${id}`, data); }
  deleteReturn(id: number): Observable<any> { return this.http.delete<any>(`/api/purchase-returns/${id}`); }

  // Other Purchases (Service / Asset / Expense Bills)
  getOtherPurchases(): Observable<any> { return this.http.get<any>('/api/other-purchases'); }
  getOtherPurchaseById(id: number): Observable<any> { return this.http.get<any>(`/api/other-purchases/${id}`); }
  getNextOtherBillNo(): Observable<any> { return this.http.get<any>('/api/other-purchases/next-no'); }
  createOtherPurchase(data: any): Observable<any> { return this.http.post<any>('/api/other-purchases', data); }
  updateOtherPurchase(id: number, data: any): Observable<any> { return this.http.put<any>(`/api/other-purchases/${id}`, data); }
  deleteOtherPurchase(id: number): Observable<any> { return this.http.delete<any>(`/api/other-purchases/${id}`); }
}
