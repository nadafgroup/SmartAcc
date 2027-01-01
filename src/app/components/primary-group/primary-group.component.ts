import { DssGridComponent, DssGridColumn } from '../../shared/dss-grid/dss-grid.component';
import { DssToolbarComponent } from '../../shared/dss-toolbar/dss-toolbar.component';
import { Component, OnInit, ChangeDetectionStrategy} from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormBuilder, FormGroup, Validators, ReactiveFormsModule } from '@angular/forms';
import { FormsModule } from '@angular/forms';
import { Router } from '@angular/router';
import { PrimaryGroupService, PrimaryGroup } from '../../services/primary-group.service';

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-primary-group',
  standalone: true,
  imports: [CommonModule, ReactiveFormsModule, FormsModule, DssGridComponent, DssToolbarComponent],
  templateUrl: './primary-group.component.html',
  styleUrls: ['./primary-group.component.scss']
})
export class PrimaryGroupComponent implements OnInit {
  gridColumns: DssGridColumn[] = [
      {
          "key": "PrimaryGroupCode",
          "label": "Code",
          "width": "120px"
      },
      {
          "key": "PrimaryGroupName",
          "label": "Primary Group Name",
          "width": "210px"
      },
      {
          "key": "GroupType",
          "label": "Type",
          "type": "badge",
          "width": "115px"
      },
      {
          "key": "NatureOfAccount",
          "label": "Nature",
          "type": "badge",
          "width": "105px"
      },
      {
          "key": "OpeningBalance",
          "label": "Opening Bal",
          "type": "currency",
          "width": "125px"
      },
      {
          "key": "IsActive",
          "label": "Status",
          "type": "status",
          "width": "90px"
      },
      {
          "key": "IsConfirmed",
          "label": "Confirmed",
          "type": "bool",
          "width": "100px"
      }
  ];

  groups: PrimaryGroup[] = [];
  filteredGroups: PrimaryGroup[] = [];
  searchTerm: string = '';
  groupForm: FormGroup;
  isEditMode: boolean = false;
  selectedGroupId: number | null = null;
  selectedRowId: number | null = null;
  loading: boolean = false;
  error: string = '';
  success: string = '';
  showForm: boolean = false;
  isFormFilled: boolean = false;

  // Dropdown options
  groupTypes = ['Assets', 'Liabilities', 'Income', 'Expenses', 'Equity'];
  natureOfAccount = ['Debit', 'Credit'];

  constructor(
    private fb: FormBuilder,
    private groupService: PrimaryGroupService,
    private router: Router
  ) {
    this.groupForm = this.fb.group({
      PrimaryGroupCode: ['', [Validators.required, Validators.maxLength(50)]],
      PrimaryGroupName: ['', [Validators.required, Validators.maxLength(100)]],
      GroupType: [''],
      NatureOfAccount: [''],
      OpeningBalance: [0],
      IsActive: [true],
      Remarks: ['']
    });
  }

  ngOnInit(): void {
    this.loadGroups();
  }

  loadGroups(): void {
    this.loading = true;
    this.error = '';
    this.groupService.getAll().subscribe({
      next: (response) => {
        console.log('Primary groups response:', response);
        if (response.success) {
          this.groups = response.data || [];
          this.applyFilter();
        } else {
          this.error = response.message || 'Error loading primary groups';
        }
        this.loading = false;
      },
      error: (err) => {
        console.error('Error loading primary groups:', err);
        this.error = err.error?.message || err.message || 'Error loading primary groups';
        this.loading = false;
      }
    });
  }



  applyFilter(): void {
    const term = this.searchTerm.toLowerCase().trim();
    if (!term) {
      this.filteredGroups = this.groups;
      return;
    }
    this.filteredGroups = this.groups.filter(group =>
      group.PrimaryGroupCode?.toLowerCase().includes(term) ||
      group.PrimaryGroupName?.toLowerCase().includes(term) ||
      group.AccountGroupName?.toLowerCase().includes(term) ||
      group.AccountInfoName?.toLowerCase().includes(term)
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
    this.groupForm.reset({
      OpeningBalance: 0,
      IsActive: true
    });
    this.isEditMode = false;
    this.selectedGroupId = null;
    this.error = '';
    this.success = '';
  }

  onSubmit(): void {
    if (this.groupForm.invalid) {
      Object.keys(this.groupForm.controls).forEach(key => {
        this.groupForm.get(key)?.markAsTouched();
      });
      return;
    }

    this.loading = true;
    const groupData = this.groupForm.value;

    if (this.isEditMode && this.selectedGroupId) {
      this.groupService.update(this.selectedGroupId, groupData).subscribe({
        next: (response) => {
          if (response.success) {
            this.success = 'Primary Group updated successfully!';
            this.loadGroups();
            setTimeout(() => {
              this.resetForm();
              this.showForm = false;
            }, 2000);
          }
          this.loading = false;
        },
        error: (err) => {
          this.error = err.error?.message || 'Error updating primary group';
          this.loading = false;
          console.error(err);
        }
      });
    } else {
      this.groupService.create(groupData).subscribe({
        next: (response) => {
          if (response.success) {
            this.success = 'Primary Group created successfully!';
            if (response.data && response.data.PrimaryGroupID) {
              this.groups.unshift(response.data);
              this.selectedRowId = response.data.PrimaryGroupID;
            }
            this.loadGroups();
            setTimeout(() => {
              this.resetForm();
              this.showForm = false;
            }, 1500);
          }
          this.loading = false;
        },
        error: (err) => {
          this.error = err.error?.message || 'Error creating primary group';
          this.loading = false;
          console.error(err);
        }
      });
    }
  }

  editGroup(group: PrimaryGroup): void {
    this.isEditMode = true;
    this.selectedGroupId = group.PrimaryGroupID!;
    this.selectedRowId = group.PrimaryGroupID!;
    this.showForm = true;
    this.isFormFilled = false;

    this.groupForm.patchValue({
      PrimaryGroupCode: group.PrimaryGroupCode,
      PrimaryGroupName: group.PrimaryGroupName,
      GroupType: group.GroupType || '',
      NatureOfAccount: group.NatureOfAccount || '',
      OpeningBalance: group.OpeningBalance || 0,
      IsActive: group.IsActive !== undefined ? group.IsActive : true,
      Remarks: group.Remarks || ''
    });
  }

  deleteGroup(id: number): void {
    if (confirm('Are you sure you want to delete this primary group?')) {
      this.loading = true;
      this.groupService.delete(id).subscribe({
        next: (response) => {
          if (response.success) {
            this.success = 'Primary Group deleted successfully!';
            this.loadGroups();
            setTimeout(() => this.success = '', 3000);
          }
          this.loading = false;
        },
        error: (err) => {
          this.error = err.error?.message || 'Error deleting primary group';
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
      const group = this.groups.find(g => g.PrimaryGroupID === this.selectedRowId);
      if (group) {
        this.editGroup(group);
      }
    }
  }

  deleteSelected(): void {
    if (this.selectedRowId) {
      this.deleteGroup(this.selectedRowId);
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
    if (this.showForm && this.selectedRowId === -1) {
      if (this.groupForm.invalid) {
        Object.keys(this.groupForm.controls).forEach(key => {
          this.groupForm.get(key)?.markAsTouched();
        });
        this.error = 'Please fill all required fields before confirming';
        setTimeout(() => this.error = '', 3000);
        return;
      }

      this.loading = true;
      const groupData = this.groupForm.value;
      this.groupService.create(groupData).subscribe({
        next: (response) => {
          if (response.success && response.data && response.data.PrimaryGroupID) {
            const id = response.data.PrimaryGroupID;
            this.groupService.confirm(id).subscribe({
              next: (confirmResponse) => {
                this.loading = false;
                if (confirmResponse.success) {
                  this.success = 'Primary Group created and confirmed successfully!';
                  this.isFormFilled = true;
                  this.loadGroups();
                  setTimeout(() => {
                    this.success = '';
                    this.resetForm();
                    this.showForm = false;
                    this.selectedRowId = null;
                    this.isFormFilled = false;
                  }, 2000);
                }
              },
              error: (err) => {
                this.loading = false;
                this.success = 'Primary Group created successfully!';
                this.isFormFilled = true;
                this.loadGroups();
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
            this.error = response.message || 'Error creating primary group';
            setTimeout(() => this.error = '', 3000);
          }
        },
        error: (err) => {
          this.loading = false;
          this.error = err.error?.message || 'Error creating primary group';
          setTimeout(() => this.error = '', 3000);
          console.error(err);
        }
      });
    } else if (this.showForm && this.isEditMode && this.selectedGroupId) {
      if (this.groupForm.invalid) {
        Object.keys(this.groupForm.controls).forEach(key => {
          this.groupForm.get(key)?.markAsTouched();
        });
        this.error = 'Please fill all required fields before confirming';
        setTimeout(() => this.error = '', 3000);
        return;
      }

      this.loading = true;
      const groupData = this.groupForm.value;
      this.groupService.update(this.selectedGroupId, groupData).subscribe({
        next: (response) => {
          if (response.success) {
            this.groupService.confirm(this.selectedGroupId!).subscribe({
              next: (confirmResponse) => {
                this.loading = false;
                if (confirmResponse.success) {
                  this.success = 'Primary Group updated and confirmed successfully!';
                  this.isFormFilled = true;
                  this.loadGroups();
                  setTimeout(() => {
                    this.success = '';
                    this.resetForm();
                    this.showForm = false;
                    this.selectedRowId = null;
                    this.isFormFilled = false;
                  }, 2000);
                }
              },
              error: (err) => {
                this.loading = false;
                this.success = 'Primary Group updated successfully!';
                this.isFormFilled = true;
                this.loadGroups();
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
            this.error = response.message || 'Error updating primary group';
            setTimeout(() => this.error = '', 3000);
          }
        },
        error: (err) => {
          this.loading = false;
          this.error = err.error?.message || 'Error updating primary group';
          setTimeout(() => this.error = '', 3000);
          console.error(err);
        }
      });
    } else if (this.selectedRowId && this.selectedRowId > 0 && !this.showForm) {
      this.loading = true;
      this.groupService.confirm(this.selectedRowId).subscribe({
        next: (response) => {
          this.loading = false;
          if (response.success) {
            this.success = `Record ${this.selectedRowId} confirmed successfully!`;
            this.isFormFilled = true;
            this.loadGroups();
            setTimeout(() => {
              this.success = '';
              this.resetForm();
              this.showForm = false;
              this.selectedRowId = null;
              this.isFormFilled = false;
            }, 2000);
          }
        },
        error: (err) => {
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
