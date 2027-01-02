import { DssGridComponent, DssGridColumn } from '../../shared/dss-grid/dss-grid.component';
import { DssToolbarComponent } from '../../shared/dss-toolbar/dss-toolbar.component';
import { Component, OnInit, inject, ChangeDetectionStrategy} from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormBuilder, FormGroup, Validators, ReactiveFormsModule } from '@angular/forms';
import { FormsModule } from '@angular/forms';
import { Router } from '@angular/router';
import { BranchService, Branch } from '../../services/branch.service';
import { FirmService } from '../../services/firm.service';

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-branches',
  standalone: true,
  imports: [CommonModule, ReactiveFormsModule, FormsModule, DssGridComponent, DssToolbarComponent],
  templateUrl: './branches.component.html',
  styleUrls: ['./branches.component.scss']
})
export class BranchesComponent implements OnInit {
  gridColumns: DssGridColumn[] = [
      {
          "key": "Code",
          "label": "Branch Code",
          "width": "120px"
      },
      {
          "key": "Name",
          "label": "Branch Name",
          "width": "200px"
      },
      {
          "key": "FirmName",
          "label": "Firm",
          "width": "180px"
      },
      {
          "key": "ContactPerson",
          "label": "Contact Person",
          "width": "150px"
      },
      {
          "key": "Place",
          "label": "Place",
          "width": "120px"
      },
      {
          "key": "GSTIN",
          "label": "GSTIN",
          "width": "155px"
      },
      {
          "key": "IsActive",
          "label": "Status",
          "type": "status",
          "width": "95px"
      }
  ];

  branches: Branch[] = [];
  filteredBranches: Branch[] = [];
  firms: any[] = [];
  searchTerm: string = '';
  branchForm: FormGroup;
  isEditMode: boolean = false;
  selectedBranchId: number | null = null;
  selectedRowId: number | null = null;
  loading: boolean = false;
  error: string = '';
  success: string = '';
  showForm: boolean = false;
  isFormFilled: boolean = false;

  private fb = inject(FormBuilder);
  private branchService = inject(BranchService);
  private firmService = inject(FirmService);
  private router = inject(Router);

  constructor() {
    this.branchForm = this.fb.group({
      FirmID: ['', Validators.required],
      Code: ['', [Validators.required, Validators.maxLength(50)]],
      Name: ['', [Validators.required, Validators.maxLength(200)]],
      GSTIN: ['', [Validators.maxLength(15), Validators.pattern(/^[0-9A-Za-z]{0,15}$/)]],
      Address1: [''],
      Address2: [''],
      Place: [''],
      State: [''],
      Pincode: [''],
      Phone: [''],
      Mobile: [''],
      Email: ['', Validators.email],
      ContactPerson: [''],
      IsActive: [true]
    });
  }

  ngOnInit(): void {
    this.loadBranches();
    this.loadFirms();
  }

  loadBranches(): void {
    this.loading = true;
    this.branchService.getAll().subscribe({
      next: (response: any) => {
        if (response.success) {
          this.branches = response.data;
          this.applyFilter();
        }
        this.loading = false;
      },
      error: (err: any) => {
        this.error = 'Error loading branches';
        this.loading = false;
        console.error(err);
      }
    });
  }

  loadFirms(): void {
    this.firmService.getAll().subscribe({
      next: (response: any) => {
        if (response.success) {
          this.firms = response.data;
        }
      },
      error: (err: any) => {
        console.error('Error loading firms:', err);
      }
    });
  }

  applyFilter(): void {
    const term = this.searchTerm.toLowerCase().trim();
    if (!term) {
      this.filteredBranches = this.branches;
      return;
    }
    this.filteredBranches = this.branches.filter(branch =>
      branch.Code?.toLowerCase().includes(term) ||
      branch.Name?.toLowerCase().includes(term) ||
      branch.GSTIN?.toLowerCase().includes(term) ||
      branch.FirmName?.toLowerCase().includes(term) ||
      branch.Place?.toLowerCase().includes(term)
    );
  }

  toggleForm(): void {
    this.showForm = !this.showForm;
    if (!this.showForm) {
      this.resetForm();
    } else {
      this.selectedRowId = -1;
      this.isFormFilled = false;
    }
  }

  resetForm(): void {
    this.branchForm.reset({
      IsActive: true
    });
    this.isEditMode = false;
    this.selectedBranchId = null;
    this.error = '';
    this.success = '';
  }

  onSubmit(): void {
    if (this.branchForm.invalid) {
      Object.keys(this.branchForm.controls).forEach(key => {
        this.branchForm.get(key)?.markAsTouched();
      });
      return;
    }

    this.loading = true;
    const branchData = {
      ...this.branchForm.value,
      GSTIN: (this.branchForm.value.GSTIN || '').toString().trim().toUpperCase()
    };

    if (this.isEditMode && this.selectedBranchId) {
      this.branchService.update(this.selectedBranchId, branchData).subscribe({
        next: (response: any) => {
          if (response.success) {
            this.success = 'Branch updated successfully!';
            this.loadBranches();
            setTimeout(() => {
              this.resetForm();
              this.showForm = false;
            }, 2000);
          }
          this.loading = false;
        },
        error: (err: any) => {
          this.error = err.error?.message || 'Error updating branch';
          this.loading = false;
          console.error(err);
        }
      });
    } else {
      this.branchService.create(branchData).subscribe({
        next: (response: any) => {
          if (response.success) {
            this.success = 'Branch created successfully!';
            if (response.data && response.data.BranchID) {
              this.branches.unshift(response.data);
              this.selectedRowId = response.data.BranchID;
            }
            this.loadBranches();
            setTimeout(() => {
              this.resetForm();
              this.showForm = false;
            }, 1500);
          }
          this.loading = false;
        },
        error: (err: any) => {
          this.error = err.error?.message || 'Error creating branch';
          this.loading = false;
          console.error(err);
        }
      });
    }
  }

  editBranch(branch: Branch): void {
    this.isEditMode = true;
    this.selectedBranchId = branch.BranchID!;
    this.selectedRowId = branch.BranchID!;
    this.showForm = true;
    this.isFormFilled = false;

    this.branchForm.patchValue({
      FirmID: branch.FirmID,
      Code: branch.Code,
      Name: branch.Name,
      GSTIN: branch.GSTIN || '',
      Address1: branch.Address1 || '',
      Address2: branch.Address2 || '',
      Place: branch.Place || '',
      State: branch.State || '',
      Pincode: branch.Pincode || '',
      Phone: branch.Phone || '',
      Mobile: branch.Mobile || '',
      Email: branch.Email || '',
      ContactPerson: branch.ContactPerson || '',
      IsActive: branch.IsActive !== undefined ? branch.IsActive : true
    });
  }

  deleteBranch(id: number): void {
    if (confirm('Are you sure you want to delete this branch?')) {
      this.loading = true;
      this.branchService.delete(id).subscribe({
        next: (response: any) => {
          if (response.success) {
            this.success = 'Branch deleted successfully!';
            this.loadBranches();
            setTimeout(() => this.success = '', 3000);
          }
          this.loading = false;
        },
        error: (err: any) => {
          this.error = err.error?.message || 'Error deleting branch';
          this.loading = false;
          console.error(err);
        }
      });
    }
  }

  cancel(): void {
    this.resetForm();
    this.showForm = false;
  }

  selectRow(id: number): void {
    this.selectedRowId = this.selectedRowId === id ? null : id;
  }

  onEdit(): void {
    if (this.selectedRowId) {
      const branch = this.branches.find(b => b.BranchID === this.selectedRowId);
      if (branch) {
        this.editBranch(branch);
      }
    }
  }

  deleteSelected(): void {
    if (this.selectedRowId) {
      this.deleteBranch(this.selectedRowId);
    }
  }

  onPrint(): void {
    window.print();
  }

  onAttach(): void {
    this.success = 'Attach functionality - select file to attach';
    setTimeout(() => this.success = '', 3000);
  }

  onConfirm(): void {
    // Add new record: save then confirm
    if (this.showForm && this.selectedRowId === -1) {
      if (this.branchForm.invalid) {
        Object.keys(this.branchForm.controls).forEach(key => {
          this.branchForm.get(key)?.markAsTouched();
        });
        this.error = 'Please fill all required fields before confirming';
        setTimeout(() => this.error = '', 3000);
        return;
      }

      this.loading = true;
      const branchData = this.branchForm.value;
      this.branchService.create(branchData).subscribe({
        next: (response: any) => {
          if (response.success) {
            const newId = response.data && response.data.BranchID ? response.data.BranchID : response.data;
            if (newId) {
              this.selectedRowId = newId;
              this.branchService.confirm(newId).subscribe({
                next: (confirmResponse: any) => {
                  this.loading = false;
                  if (confirmResponse.success) {
                    this.success = 'Branch created and confirmed successfully!';
                  } else {
                    this.success = 'Branch created successfully!';
                  }
                  this.isFormFilled = true;
                  this.loadBranches();
                  setTimeout(() => {
                    this.success = '';
                    this.resetForm();
                    this.showForm = false;
                    this.selectedRowId = null;
                    this.isFormFilled = false;
                  }, 2000);
                },
                error: (err: any) => {
                  this.loading = false;
                  this.success = 'Branch created successfully!';
                  this.isFormFilled = true;
                  this.loadBranches();
                  setTimeout(() => {
                    this.success = '';
                    this.resetForm();
                    this.showForm = false;
                    this.selectedRowId = null;
                    this.isFormFilled = false;
                  }, 3000);
                  console.error('Confirm error:', err);
                }
              });
            } else {
              this.loading = false;
              this.error = 'Error: No BranchID returned from server';
              setTimeout(() => this.error = '', 3000);
            }
          } else {
            this.loading = false;
            this.error = response.message || 'Error creating branch';
            setTimeout(() => this.error = '', 3000);
          }
        },
        error: (err: any) => {
          this.loading = false;
          this.error = err.error?.message || 'Error creating branch';
          setTimeout(() => this.error = '', 3000);
          console.error(err);
        }
      });
    } else if (this.showForm && this.isEditMode && this.selectedBranchId) {
      // Edit mode: update then confirm
      if (this.branchForm.invalid) {
        Object.keys(this.branchForm.controls).forEach(key => {
          this.branchForm.get(key)?.markAsTouched();
        });
        this.error = 'Please fill all required fields before confirming';
        setTimeout(() => this.error = '', 3000);
        return;
      }

      this.loading = true;
      const branchData = this.branchForm.value;
      this.branchService.update(this.selectedBranchId, branchData).subscribe({
        next: (response: any) => {
          if (response.success) {
            this.branchService.confirm(this.selectedBranchId!).subscribe({
              next: (confirmResponse: any) => {
                this.loading = false;
                this.success = confirmResponse.success
                  ? 'Branch updated and confirmed successfully!'
                  : 'Branch updated successfully!';
                this.isFormFilled = true;
                this.loadBranches();
                setTimeout(() => {
                  this.success = '';
                  this.resetForm();
                  this.showForm = false;
                  this.selectedRowId = null;
                  this.isFormFilled = false;
                }, 2000);
              },
              error: (err: any) => {
                this.loading = false;
                this.success = 'Branch updated successfully!';
                this.isFormFilled = true;
                this.loadBranches();
                setTimeout(() => {
                  this.success = '';
                  this.resetForm();
                  this.showForm = false;
                  this.selectedRowId = null;
                  this.isFormFilled = false;
                }, 3000);
                console.error('Confirm error:', err);
              }
            });
          } else {
            this.loading = false;
            this.error = response.message || 'Error updating branch';
            setTimeout(() => this.error = '', 3000);
          }
        },
        error: (err: any) => {
          this.loading = false;
          this.error = err.error?.message || 'Error updating branch';
          setTimeout(() => this.error = '', 3000);
          console.error(err);
        }
      });
    } else if (this.selectedRowId && this.selectedRowId > 0 && !this.showForm) {
      // Confirm an existing saved record
      this.loading = true;
      const branchId = this.selectedRowId as number;
      this.branchService.confirm(branchId).subscribe({
        next: (response: any) => {
          this.loading = false;
          if (response.success) {
            this.success = `Record ${branchId} confirmed successfully!`;
            this.isFormFilled = true;
            this.loadBranches();
            setTimeout(() => {
              this.success = '';
              this.selectedRowId = null;
              this.isFormFilled = false;
            }, 2000);
          } else {
            this.error = response.message || 'Error confirming record';
            setTimeout(() => this.error = '', 3000);
          }
        },
        error: (err: any) => {
          this.loading = false;
          this.error = err.error?.message || 'Error confirming record';
          setTimeout(() => this.error = '', 3000);
          console.error(err);
        }
      });
    } else {
      this.error = 'Please select a valid record to confirm';
      setTimeout(() => this.error = '', 3000);
    }
  }

  onUndo(): void {
    this.resetForm();
    this.showForm = false;
    this.selectedRowId = null;
    this.isFormFilled = false;
    this.success = 'Undo successful - changes reverted';
    setTimeout(() => this.success = '', 3000);
  }

  onClose(): void {
    this.resetForm();
    this.showForm = false;
    this.selectedRowId = null;
    this.isFormFilled = false;
    this.router.navigate(['/dashboard']);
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
