import { Injectable } from '@angular/core';
import { HttpClient, HttpParams } from '@angular/common/http';
import { BehaviorSubject, Observable } from 'rxjs';

@Injectable({ providedIn: 'root' })
export class SecurityService {
  private apiUrl = '/api/security';
  private moduleAccessChangedSubject = new BehaviorSubject<number>(0);
  moduleAccessChanged$ = this.moduleAccessChangedSubject.asObservable();

  constructor(private http: HttpClient) {}

  notifyModuleAccessChanged(): void {
    this.moduleAccessChangedSubject.next(Date.now());
  }

  getModuleAccess(userId: number, roleId?: number | null): Observable<any> {
    let params = new HttpParams().set('userId', String(userId));
    if (roleId) params = params.set('roleId', String(roleId));
    return this.http.get<any>(`${this.apiUrl}/module-access`, { params });
  }

  saveModuleAccess(payload: { userId: number; roleId?: number | null; modules: { ModuleKey: string; HasAccess: boolean }[] }): Observable<any> {
    return this.http.put<any>(`${this.apiUrl}/module-access`, payload);
  }

  getMyModules(userId?: number | null, roleId?: number | null): Observable<any> {
    let params = new HttpParams();
    if (userId) params = params.set('userId', String(userId));
    if (roleId) params = params.set('roleId', String(roleId));
    return this.http.get<any>(`${this.apiUrl}/my-modules`, { params });
  }

  getRoles(): Observable<any> { return this.http.get<any>(`${this.apiUrl}/roles`); }
  createRole(data: any): Observable<any> { return this.http.post<any>(`${this.apiUrl}/roles`, data); }
  updateRole(id: number, data: any): Observable<any> { return this.http.put<any>(`${this.apiUrl}/roles/${id}`, data); }
  deleteRole(id: number): Observable<any> { return this.http.delete<any>(`${this.apiUrl}/roles/${id}`); }

  getModules(): Observable<any> { return this.http.get<any>(`${this.apiUrl}/modules`); }
  getPermissions(roleId: number): Observable<any> { return this.http.get<any>(`${this.apiUrl}/permissions/${roleId}`); }
  savePermissions(roleId: number, permissions: any[]): Observable<any> {
    return this.http.put<any>(`${this.apiUrl}/permissions/${roleId}`, { permissions });
  }

  getUserRoles(): Observable<any> { return this.http.get<any>(`${this.apiUrl}/user-roles`); }
  assignUserRole(userId: number, roleId: number): Observable<any> {
    return this.http.post<any>(`${this.apiUrl}/user-roles`, { userId, roleId });
  }
  resetPassword(userId: number, newPassword: string, mustChangePassword = false): Observable<any> {
    return this.http.post<any>(`${this.apiUrl}/users/${userId}/reset-password`, { newPassword, mustChangePassword });
  }
  toggleLock(userId: number, isLocked: boolean): Observable<any> {
    return this.http.post<any>(`${this.apiUrl}/users/${userId}/toggle-lock`, { isLocked });
  }

  getAuditLogs(filters?: { action?: string; module?: string; entity?: string; search?: string; limit?: number }): Observable<any> {
    let params = new HttpParams();
    if (filters?.action) params = params.set('action', filters.action);
    if (filters?.module) params = params.set('module', filters.module);
    if (filters?.entity) params = params.set('entity', filters.entity);
    if (filters?.search) params = params.set('search', filters.search);
    if (filters?.limit) params = params.set('limit', String(filters.limit));
    return this.http.get<any>(`${this.apiUrl}/audit-logs`, { params });
  }

  getAuditEntities(): Observable<any> {
    return this.http.get<any>(`${this.apiUrl}/audit-entities`);
  }
}
