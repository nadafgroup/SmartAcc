import { Component, Input, Output, EventEmitter, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';

@Component({
  selector: 'app-dss-toolbar',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.Eager,
  imports: [CommonModule],
  template: `
    <div class="dss-erp-toolbar">
      <div class="toolbar-actions">
        <button type="button" class="tb-btn tb-new" (click)="newClick.emit()" [disabled]="disableNew">
          <i class="bi bi-plus-square"></i> New
        </button>
        <span class="tb-sep"></span>
        <button type="button" class="tb-btn tb-edit" (click)="editClick.emit()" [disabled]="disableEdit" *ngIf="showEdit">
          <i class="bi bi-pencil-square"></i> Edit
        </button>
        <span class="tb-sep" *ngIf="showEdit"></span>
        <button type="button" class="tb-btn tb-save" (click)="saveClick.emit()" [disabled]="disableSave">
          <i class="bi bi-floppy-fill"></i> {{ saving ? 'Saving...' : 'Save' }}
        </button>
        <button type="button" class="tb-btn tb-undo" (click)="undoClick.emit()">
          <i class="bi bi-arrow-counterclockwise"></i> Undo
        </button>
        <span class="tb-sep"></span>
        <button type="button" class="tb-btn tb-print" (click)="printClick.emit()">
          <i class="bi bi-printer-fill"></i> Print
        </button>
        <button type="button" class="tb-btn tb-attach" (click)="attachClick.emit()" *ngIf="showAttach">
          <i class="bi bi-paperclip"></i> Attachment
        </button>
        <span class="tb-sep"></span>
        <button type="button" class="tb-btn tb-close" (click)="closeClick.emit()">
          <i class="bi bi-x-square-fill"></i> Close
        </button>
      </div>
      <div class="toolbar-title">{{ title }}</div>
    </div>
  `,
  styles: [`
    .dss-erp-toolbar {
      display: flex;
      align-items: center;
      justify-content: space-between;
      flex-wrap: wrap;
      gap: 8px;
      padding: 6px 14px;
      min-height: 42px;
      background: linear-gradient(90deg, #1a8fe3 0%, #2f9ef6 55%, #46aefb 100%);
      border: 1px solid #157bc4;
      border-radius: 5px 5px 0 0;
      margin-bottom: 0;
    }
    .toolbar-actions {
      display: flex;
      align-items: center;
      flex-wrap: wrap;
      gap: 2px;
    }
    .tb-sep {
      width: 1px;
      height: 20px;
      background: rgba(255, 255, 255, 0.35);
      margin: 0 5px;
    }
    .tb-btn {
      display: inline-flex;
      align-items: center;
      gap: 5px;
      padding: 5px 10px;
      border: none;
      border-radius: 4px;
      background: transparent;
      color: #ffffff;
      font-size: 0.8rem;
      font-weight: 600;
      cursor: pointer;
      white-space: nowrap;
      transition: background-color 0.14s ease, opacity 0.14s ease;
    }
    .tb-btn:hover:not(:disabled) {
      background: rgba(255, 255, 255, 0.2);
    }
    .tb-btn:disabled {
      opacity: 0.45;
      cursor: not-allowed;
    }
    .tb-btn i {
      font-size: 0.92rem;
    }
    .tb-new i { color: #d9f99d; }
    .tb-edit i { color: #e0f2fe; }
    .tb-save i { color: #ffffff; }
    .tb-undo i { color: #fef08a; }
    .tb-print i { color: #fde68a; }
    .tb-attach i { color: #fed7aa; }
    .tb-close i { color: #fee2e2; }
    .toolbar-title {
      font-size: 0.95rem;
      font-weight: 700;
      color: #ffffff;
      letter-spacing: 0.01em;
    }
    @media (max-width: 768px) {
      .tb-sep { display: none; }
      .tb-btn { padding: 4px 7px; font-size: 0.74rem; }
      .toolbar-title { width: 100%; font-size: 0.88rem; }
    }
  `]
})
export class DssToolbarComponent {
  @Input() title: string = '';
  @Input() disableNew: boolean = false;
  @Input() disableEdit: boolean = true;
  @Input() disableSave: boolean = false;
  @Input() saving: boolean = false;
  @Input() showEdit: boolean = true;
  @Input() showAttach: boolean = true;

  @Output() newClick = new EventEmitter<void>();
  @Output() editClick = new EventEmitter<void>();
  @Output() saveClick = new EventEmitter<void>();
  @Output() undoClick = new EventEmitter<void>();
  @Output() printClick = new EventEmitter<void>();
  @Output() attachClick = new EventEmitter<void>();
  @Output() closeClick = new EventEmitter<void>();
}
