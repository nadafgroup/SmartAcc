import { Injectable } from '@angular/core';
import { HttpClient, HttpParams } from '@angular/common/http';
import { Observable } from 'rxjs';

@Injectable({ providedIn: 'root' })
export class SalesCycleService {
  constructor(private http: HttpClient) {}

  getGodowns(): Observable<any> { return this.http.get<any>('/api/godowns'); }

  // Product Batches (FEFO)
  getBatches(productId?: number | string, includeZero = false): Observable<any> {
    let params = new HttpParams();
    if (productId) params = params.set('productId', String(productId));
    if (includeZero) params = params.set('includeZero', 'true');
    return this.http.get<any>('/api/product-batches', { params });
  }

  // Sales Quotations
  getQuotations(): Observable<any> { return this.http.get<any>('/api/sales-quotations'); }
  getQuotationById(id: number): Observable<any> { return this.http.get<any>(`/api/sales-quotations/${id}`); }
  getNextQuotationNo(): Observable<any> { return this.http.get<any>('/api/sales-quotations/next-no'); }
  getPendingQuotationItems(customerId?: number | string): Observable<any> {
    let params = new HttpParams();
    if (customerId) params = params.set('customerId', String(customerId));
    return this.http.get<any>('/api/sales-quotations/pending-items', { params });
  }
  createQuotation(data: any): Observable<any> { return this.http.post<any>('/api/sales-quotations', data); }
  updateQuotation(id: number, data: any): Observable<any> { return this.http.put<any>(`/api/sales-quotations/${id}`, data); }
  deleteQuotation(id: number): Observable<any> { return this.http.delete<any>(`/api/sales-quotations/${id}`); }

  // Sales Orders
  getSOs(): Observable<any> { return this.http.get<any>('/api/sales-orders'); }
  getSOById(id: number): Observable<any> { return this.http.get<any>(`/api/sales-orders/${id}`); }
  getNextSONo(): Observable<any> { return this.http.get<any>('/api/sales-orders/next-no'); }
  getPendingSOItems(customerId?: number | string): Observable<any> {
    let params = new HttpParams();
    if (customerId) params = params.set('customerId', String(customerId));
    return this.http.get<any>('/api/sales-orders/pending-items', { params });
  }
  createSO(data: any): Observable<any> { return this.http.post<any>('/api/sales-orders', data); }
  updateSO(id: number, data: any): Observable<any> { return this.http.put<any>(`/api/sales-orders/${id}`, data); }
  deleteSO(id: number): Observable<any> { return this.http.delete<any>(`/api/sales-orders/${id}`); }

  // Delivery Challans / DC
  getChallans(): Observable<any> { return this.http.get<any>('/api/delivery-challans'); }
  getChallanById(id: number): Observable<any> { return this.http.get<any>(`/api/delivery-challans/${id}`); }
  getNextChallanNo(): Observable<any> { return this.http.get<any>('/api/delivery-challans/next-no'); }
  getPendingChallanItems(customerId?: number | string): Observable<any> {
    let params = new HttpParams();
    if (customerId) params = params.set('customerId', String(customerId));
    return this.http.get<any>('/api/delivery-challans/pending-items', { params });
  }
  createChallan(data: any): Observable<any> { return this.http.post<any>('/api/delivery-challans', data); }
  updateChallan(id: number, data: any): Observable<any> { return this.http.put<any>(`/api/delivery-challans/${id}`, data); }
  deleteChallan(id: number): Observable<any> { return this.http.delete<any>(`/api/delivery-challans/${id}`); }

  // Sales Invoices
  getInvoices(): Observable<any> { return this.http.get<any>('/api/sales-invoices'); }
  getInvoiceById(id: number): Observable<any> { return this.http.get<any>(`/api/sales-invoices/${id}`); }
  getNextInvoiceNo(): Observable<any> { return this.http.get<any>('/api/sales-invoices/next-no'); }
  createInvoice(data: any): Observable<any> { return this.http.post<any>('/api/sales-invoices', data); }
  updateInvoice(id: number, data: any): Observable<any> { return this.http.put<any>(`/api/sales-invoices/${id}`, data); }
  deleteInvoice(id: number): Observable<any> { return this.http.delete<any>(`/api/sales-invoices/${id}`); }

  // Sales Returns / Credit Note
  getReturns(): Observable<any> { return this.http.get<any>('/api/sales-returns'); }
  getReturnById(id: number): Observable<any> { return this.http.get<any>(`/api/sales-returns/${id}`); }
  getNextReturnNo(): Observable<any> { return this.http.get<any>('/api/sales-returns/next-no'); }
  createReturn(data: any): Observable<any> { return this.http.post<any>('/api/sales-returns', data); }
  updateReturn(id: number, data: any): Observable<any> { return this.http.put<any>(`/api/sales-returns/${id}`, data); }
  deleteReturn(id: number): Observable<any> { return this.http.delete<any>(`/api/sales-returns/${id}`); }

  // Other Sales (Service / Asset Sale / Income Bills)
  getOtherSales(): Observable<any> { return this.http.get<any>('/api/other-sales'); }
  getOtherSaleById(id: number): Observable<any> { return this.http.get<any>(`/api/other-sales/${id}`); }
  getNextOtherBillNo(): Observable<any> { return this.http.get<any>('/api/other-sales/next-no'); }
  createOtherSale(data: any): Observable<any> { return this.http.post<any>('/api/other-sales', data); }
  updateOtherSale(id: number, data: any): Observable<any> { return this.http.put<any>(`/api/other-sales/${id}`, data); }
  deleteOtherSale(id: number): Observable<any> { return this.http.delete<any>(`/api/other-sales/${id}`); }
}
