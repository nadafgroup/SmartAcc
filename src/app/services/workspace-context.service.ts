import { Injectable } from '@angular/core';
import { BehaviorSubject } from 'rxjs';

export interface WorkspaceContext {
  firmId: number;
  firmName: string;
  branchId: number | null;
  branchName: string;
  financialYearId: number | null;
  yearCode: string;
  yearName: string;
  startDate: string;
  endDate: string;
}

const STORAGE_KEY = 'biznex_workspace_context';

@Injectable({ providedIn: 'root' })
export class WorkspaceContextService {
  private contextSubject = new BehaviorSubject<WorkspaceContext | null>(this.readStored());
  context$ = this.contextSubject.asObservable();

  private readStored(): WorkspaceContext | null {
    try {
      const raw = localStorage.getItem(STORAGE_KEY);
      return raw ? JSON.parse(raw) : null;
    } catch {
      return null;
    }
  }

  getContext(): WorkspaceContext | null {
    return this.contextSubject.value;
  }

  setContext(ctx: WorkspaceContext): void {
    try {
      localStorage.setItem(STORAGE_KEY, JSON.stringify(ctx));
    } catch {}
    this.contextSubject.next(ctx);
  }

  clear(): void {
    try {
      localStorage.removeItem(STORAGE_KEY);
    } catch {}
    this.contextSubject.next(null);
  }

  getScopeLabel(): string {
    const ctx = this.contextSubject.value;
    if (!ctx) return '';
    return [ctx.firmName, ctx.branchName, ctx.yearCode].filter(Boolean).join(' · ');
  }

  /** Appends firmId, branchId, financialYearId query params (useful for window.open PDF/Excel links). */
  appendScopeParams(url: string): string {
    const ctx = this.contextSubject.value;
    if (!ctx) return url;
    const parts: string[] = [];
    if (ctx.firmId) parts.push(`firmId=${encodeURIComponent(ctx.firmId)}`);
    if (ctx.branchId) parts.push(`branchId=${encodeURIComponent(ctx.branchId)}`);
    if (ctx.financialYearId) parts.push(`financialYearId=${encodeURIComponent(ctx.financialYearId)}`);
    if (parts.length === 0) return url;
    return `${url}${url.includes('?') ? '&' : '?'}${parts.join('&')}`;
  }
}
