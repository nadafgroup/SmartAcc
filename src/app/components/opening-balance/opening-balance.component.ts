import { DssGridComponent, DssGridColumn } from '../../shared/dss-grid/dss-grid.component';
import { DssToolbarComponent } from '../../shared/dss-toolbar/dss-toolbar.component';
import { AccountPickerComponent } from '../../shared/account-picker/account-picker.component';
import { Component, OnInit, ChangeDetectionStrategy} from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule, ReactiveFormsModule, FormBuilder, FormGroup, Validators } from '@angular/forms';
import { Router } from '@angular/router';
import { OpeningBalanceService, OpeningBalanceRecord } from '../../services/opening-balance.service';
import { AccountInfoService, AccountInfo } from '../../services/account-info.service';
import { WorkspaceContextService } from '../../services/workspace-context.service';

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-opening-balance',
  standalone: true,
  imports: [CommonModule, FormsModule, ReactiveFormsModule, DssGridComponent, DssToolbarComponent, AccountPickerComponent],
  templateUrl: './opening-balance.component.html',
  styleUrls: ['./opening-balance.component.scss']
})
export class OpeningBalanceComponent implements OnInit {
  gridColumns: DssGridColumn[] = [
      {
          "key": "AccountCode",
          "label": "Account Code",
          "width": "130px"
      },
      {
          "key": "AccountName",
          "label": "Account Name",
          "width": "210px"
      },
      {
          "key": "GroupName",
          "label": "Group",
          "width": "160px"
      },
      {
          "key": "FinancialYear",
          "label": "Fin. Year",
          "width": "115px"
      },
      {
          "key": "BranchName",
          "label": "Branch",
          "width": "110px"
      },
      {
          "key": "OpeningBalance",
          "label": "Amount",
          "type": "currency",
          "width": "135px"
      },
      {
          "key": "BalanceType",
          "label": "Type",
          "type": "balanceType",
          "width": "80px"
      },
      {
          "key": "IsPosted",
          "label": "Status",
          "type": "status",
          "width": "95px"
      }
  ];

  records: OpeningBalanceRecord[] = [];
  filteredRecords: OpeningBalanceRecord[] = [];
  accounts: AccountInfo[] = [];
  showForm: boolean = false;
  isEditMode: boolean = false;
  editId: number | null = null;
  loading: boolean = false;
  error: string = '';
  success: string = '';
  searchTerm: string = '';
  existingBalance: number | null = null;
  existingBalanceType: string | null = null;
  selectedAccountName: string = '';

  openingBalanceForm!: FormGroup;

  constructor(
    private fb: FormBuilder,
    private openingBalanceService: OpeningBalanceService,
    private accountService: AccountInfoService,
    private router: Router,
    public workspaceCtx: WorkspaceContextService
  ) {}

  ngOnInit(): void {
    this.initForm();
    this.loadData();
    this.loadAccounts();
    // Listen for account selection changes to load existing balance
    this.openingBalanceForm.get('AccountID')?.valueChanges.subscribe(accountId => {
      if (accountId) {
        this.loadAccountBalance(accountId);
      }
    });
  }

  loadAccountBalance(accountId: number): void {
    // Reset existing balance while loading
    this.existingBalance = null;
    this.existingBalanceType = null;
    
    this.accountService.getAccount(accountId).subscribe({
      next: (response) => {
        console.log('Account data:', response);
        if (response.success && response.data) {
          const account = response.data;
          // If account has existing opening balance, show it
          const balance = account.OpeningBalance;
          if (balance !== undefined && balance !== null && balance !== 0) {
            // Only update form if not in edit mode (edit mode has its own data)
            if (!this.isEditMode) {
              this.openingBalanceForm.patchValue({
                OpeningBalance: balance,
                BalanceType: account.BalanceType || 'Dr'
              }, { emitEvent: false });
            }
            // Show existing balance info below the field
            this.existingBalance = balance;
            this.existingBalanceType = account.BalanceType || 'Dr';
          } else {
            this.existingBalance = null;
            this.existingBalanceType = null;
          }
        }
      },
      error: (err) => {
        console.error('Failed to load account balance:', err);
        this.error = 'Could not load account balance';
        setTimeout(() => this.error = '', 3000);
      }
    });
  }

  initForm(): void {
    this.openingBalanceForm = this.fb.group({
      AccountID: ['', [Validators.required]],
      BalanceType: ['Dr', [Validators.required]],
      OpeningBalance: [0, [Validators.required, Validators.min(0)]],
      FinancialYear: ['2025-2026', [Validators.required]]
    });
  }

  loadData(): void {
    this.loading = true;
    this.openingBalanceService.getAll().subscribe({
      next: (response) => {
        if (response.success) {
          this.records = response.data || [];
          this.applyFilter();
        }
        this.loading = false;
      },
      error: (err) => {
        this.error = 'Failed to load opening balance records';
        this.loading = false;
        console.error(err);
      }
    });
  }

  loadAccounts(): void {
    this.accountService.getAccounts().subscribe({
      next: (response) => {
        if (response.success) {
          this.accounts = response.data || [];
        }
      },
      error: (err) => {
        console.error('Failed to load accounts:', err);
      }
    });
  }

  toggleForm(): void {
    if (this.showForm) {
      this.showForm = false;
      this.isEditMode = false;
      this.editId = null;
      this.openingBalanceForm.reset({ BalanceType: 'Dr', OpeningBalance: 0, FinancialYear: '2025-2026' });
    } else {
      this.showForm = true;
      this.isEditMode = false;
      this.editId = null;
      this.openingBalanceForm.reset({ BalanceType: 'Dr', OpeningBalance: 0, FinancialYear: '2025-2026' });
    }
  }

  onSubmit(): void {
    if (this.openingBalanceForm.invalid) {
      Object.keys(this.openingBalanceForm.controls).forEach(key => {
        const control = this.openingBalanceForm.get(key);
        control?.markAsTouched();
      });
      return;
    }

    const formData = this.openingBalanceForm.value;

    if (this.isEditMode && this.editId) {
      this.openingBalanceService.update(this.editId, formData).subscribe({
        next: (response) => {
          if (response.success) {
            this.success = 'Opening balance updated successfully!';
            this.loadData();
            this.toggleForm();
            setTimeout(() => this.success = '', 3000);
          }
        },
        error: (err) => {
          this.error = err.error?.message || 'Failed to update opening balance';
          console.error(err);
          setTimeout(() => this.error = '', 3000);
        }
      });
    } else {
      this.openingBalanceService.create(formData).subscribe({
        next: (response) => {
          if (response.success) {
            this.success = 'Opening balance created successfully!';
            this.loadData();
            this.toggleForm();
            setTimeout(() => this.success = '', 3000);
          }
        },
        error: (err) => {
          this.error = err.error?.message || 'Failed to create opening balance';
          console.error(err);
          setTimeout(() => this.error = '', 3000);
        }
      });
    }
  }

  editRecord(record: OpeningBalanceRecord): void {
    const id = record.OpeningBalanceID || null;
    this.editId = id;
    this.isEditMode = true;
    this.showForm = true;
    this.openingBalanceForm.patchValue({
      AccountID: record.AccountID,
      BalanceType: record.BalanceType,
      OpeningBalance: record.OpeningBalance,
      FinancialYear: record.FinancialYear
    });

    // If the record is posted/confirmed, revert it to draft so it can be edited.
    if (record.IsPosted && id) {
      this.openingBalanceService.unconfirm(id).subscribe({
        next: () => {
          this.success = 'Confirmed record reopened for editing - please Confirm again after changes';
          this.loadData();
          setTimeout(() => this.success = '', 4000);
        },
        error: (err) => {
          this.error = err.error?.message || 'Failed to reopen record for editing';
          setTimeout(() => this.error = '', 3000);
        }
      });
    }
  }

  deleteRecord(id: number): void {
    const record = this.records.find(r => r.OpeningBalanceID === id);
    if (record?.IsPosted) {
      this.error = 'Cannot delete a posted record';
      setTimeout(() => this.error = '', 3000);
      return;
    }
    if (confirm('Are you sure you want to delete this opening balance record?')) {
      this.openingBalanceService.delete(id).subscribe({
        next: (response) => {
          if (response.success) {
            this.success = 'Record deleted successfully!';
            this.loadData();
            setTimeout(() => this.success = '', 3000);
          }
        },
        error: (err) => {
          this.error = err.error?.message || 'Failed to delete record';
          console.error(err);
          setTimeout(() => this.error = '', 3000);
        }
      });
    }
  }

  postRecord(id: number): void {
    const record = this.records.find(r => r.OpeningBalanceID === id);
    if (record?.IsPosted) {
      this.error = 'Record is already posted';
      setTimeout(() => this.error = '', 3000);
      return;
    }
    if (confirm('Are you sure you want to post this opening balance record? This action cannot be undone.')) {
      this.openingBalanceService.postRecord(id).subscribe({
        next: (response) => {
          if (response.success) {
            this.success = 'Opening balance posted successfully!';
            this.loadData();
            setTimeout(() => this.success = '', 3000);
          }
        },
        error: (err) => {
          this.error = err.error?.message || 'Failed to post record';
          console.error(err);
          setTimeout(() => this.error = '', 3000);
        }
      });
    }
  }

  applyFilter(event?: any): void {
    if (event) {
      this.searchTerm = event.target.value.toLowerCase().trim();
    }
    if (!this.searchTerm) {
      this.filteredRecords = [...this.records];
      return;
    }
    this.filteredRecords = this.records.filter(r =>
      (r.AccountCode && r.AccountCode.toLowerCase().includes(this.searchTerm)) ||
      (r.AccountName && r.AccountName.toLowerCase().includes(this.searchTerm)) ||
      (r.GroupName && r.GroupName.toLowerCase().includes(this.searchTerm)) ||
      (r.FinancialYear && r.FinancialYear.toLowerCase().includes(this.searchTerm))
    );
  }

  selectedRowId: number | null = null;

  selectRow(id: number): void {
    this.selectedRowId = this.selectedRowId === id ? null : id;
  }

  onEdit(): void {
    if (!this.selectedRowId) return;
    const record = this.records.find(r => r.OpeningBalanceID === this.selectedRowId);
    if (record) {
      this.editRecord(record);
    }
  }

  deleteSelected(): void {
    if (!this.selectedRowId) return;
    this.deleteRecord(this.selectedRowId);
  }

  postSelected(): void {
    if (!this.selectedRowId) return;
    this.postRecord(this.selectedRowId);
  }

  onConfirm(): void {
    if (this.openingBalanceForm.invalid) {
      Object.keys(this.openingBalanceForm.controls).forEach(key => {
        this.openingBalanceForm.get(key)?.markAsTouched();
      });
      return;
    }

    const formData = this.openingBalanceForm.value;

    if (this.isEditMode && this.editId) {
      // Update existing record, then confirm it
      this.openingBalanceService.update(this.editId, formData).subscribe({
        next: (updateResponse) => {
          if (updateResponse.success) {
            this.openingBalanceService.confirm(this.editId as number).subscribe({
              next: (confirmResponse) => {
                if (confirmResponse.success) {
                  this.success = 'Opening balance confirmed successfully!';
                  this.loadData();
                  this.toggleForm();
                  this.selectedRowId = null;
                  setTimeout(() => this.success = '', 3000);
                }
              },
              error: (err) => {
                this.error = err.error?.message || 'Failed to confirm opening balance';
                console.error(err);
                setTimeout(() => this.error = '', 3000);
              }
            });
          }
        },
        error: (err) => {
          this.error = err.error?.message || 'Failed to update opening balance';
          console.error(err);
          setTimeout(() => this.error = '', 3000);
        }
      });
    } else {
      // Create new record, then confirm it
      this.openingBalanceService.create(formData).subscribe({
        next: (createResponse) => {
          if (createResponse.success && createResponse.data) {
            const newId = createResponse.data.OpeningBalanceID;
            this.openingBalanceService.confirm(newId).subscribe({
              next: (confirmResponse) => {
                if (confirmResponse.success) {
                  this.success = 'Opening balance confirmed successfully!';
                  this.loadData();
                  this.toggleForm();
                  this.selectedRowId = null;
                  setTimeout(() => this.success = '', 3000);
                }
              },
              error: (err) => {
                this.error = err.error?.message || 'Failed to confirm opening balance';
                console.error(err);
                setTimeout(() => this.error = '', 3000);
              }
            });
          }
        },
        error: (err) => {
          this.error = err.error?.message || 'Failed to create opening balance';
          console.error(err);
          setTimeout(() => this.error = '', 3000);
        }
      });
    }
  }

  onUndo(): void {
    this.showForm = false;
    this.isEditMode = false;
    this.editId = null;
    this.selectedRowId = null;
    this.openingBalanceForm.reset({ BalanceType: 'Dr', OpeningBalance: 0, FinancialYear: '2025-2026' });
  }

  onPrint(): void {
    window.print();
  }

  onClose(): void {
    this.showForm = false;
    this.isEditMode = false;
    this.editId = null;
    this.selectedRowId = null;
    this.openingBalanceForm.reset({ BalanceType: 'Dr', OpeningBalance: 0, FinancialYear: '2025-2026' });
    this.router.navigate(['/dashboard']);
  }

  get postedCount(): number {
    return this.records.filter(r => r.IsPosted).length;
  }

  get pendingCount(): number {
    return this.records.filter(r => !r.IsPosted).length;
  }

  closeEditForm(): void {
    this.showForm = false;
    this.isEditMode = false;
    this.selectedRowId = null;
    if (typeof (this as any).resetForm === 'function') {
      (this as any).resetForm();
    }
  }

  startNewRecord(): void {
    this.selectedRowId = null;
    this.isEditMode = false;
    if (typeof (this as any).resetForm === 'function') {
      (this as any).resetForm();
    }
    this.showForm = true;
  }
}
