import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable } from 'rxjs';

@Injectable({ providedIn: 'root' })
export class GstConfigService {
  constructor(private http: HttpClient) {}

  // Configuration
  getSystemConfig(): Observable<any> { return this.http.get<any>('/api/config/system'); }
  saveSystemConfig(data: any): Observable<any> { return this.http.put<any>('/api/config/system', data); }

  // Application Settings
  getAppSettings(): Observable<any> { return this.http.get<any>('/api/config/app-settings'); }
  saveAppSettings(settings: any[]): Observable<any> { return this.http.put<any>('/api/config/app-settings', { settings }); }

  // Voucher Print Settings
  getPrintSettings(): Observable<any> { return this.http.get<any>('/api/config/print-settings'); }
  addPrintSetting(row: any): Observable<any> { return this.http.post<any>('/api/config/print-settings', row); }
  savePrintSettings(rows: any[]): Observable<any> { return this.http.put<any>('/api/config/print-settings', { rows }); }
  deletePrintSetting(id: number): Observable<any> { return this.http.delete<any>(`/api/config/print-settings/${id}`); }

  // GST E-Invoice & E-Way Bill
  getGstOverview(): Observable<any> { return this.http.get<any>('/api/gst/overview'); }
  generateEInvoice(saleId: number): Observable<any> { return this.http.post<any>(`/api/gst/einvoice/${saleId}/generate`, {}); }
  cancelEInvoice(saleId: number, reason: string): Observable<any> { return this.http.post<any>(`/api/gst/einvoice/${saleId}/cancel`, { reason }); }
  getEInvoiceJsonUrl(saleId: number): string { return `/api/gst/einvoice/${saleId}/json`; }

  getEWayBill(docType: string, docId: number): Observable<any> { return this.http.get<any>(`/api/gst/eway/${docType}/${docId}`); }
  saveEWayBill(payload: any): Observable<any> { return this.http.post<any>('/api/gst/eway/save', payload); }
  getEWayJsonUrl(docType: string, docId: number): string { return `/api/gst/eway/${docType}/${docId}/json`; }
}
