import { DssGridComponent, DssGridColumn } from '../../shared/dss-grid/dss-grid.component';
import { DssToolbarComponent } from '../../shared/dss-toolbar/dss-toolbar.component';
import { Component, OnInit, ChangeDetectionStrategy} from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule, ReactiveFormsModule, FormBuilder, FormGroup, Validators } from '@angular/forms';
import { RouterModule, Router } from '@angular/router';
import { ProductsService } from '../../services/products.service.js';
import { ProductCatalogService } from '../../services/product-catalog.service';
import { UnitService } from '../../services/unit.service';
import { SearchSelectComponent } from '../../shared/search-select/search-select.component';

interface Product {
  ProductID?: number;
  ProductCode: string;
  ProductName: string;
  Category: string;
  Price: number;
  StockQuantity: number;
  IsActive: boolean;
  Remarks?: string;
  CreatedAt?: string;
  UpdatedAt?: string;
}

@Component({
  changeDetection: ChangeDetectionStrategy.Eager,
  selector: 'app-products',
  standalone: true,
  imports: [CommonModule, FormsModule, ReactiveFormsModule, RouterModule, DssGridComponent, DssToolbarComponent, SearchSelectComponent],
  templateUrl: './products.component.html',
  styleUrls: ['./products.component.scss']
})
export class ProductsComponent implements OnInit {
  gridColumns: DssGridColumn[] = [
      {
          "key": "ProductCode",
          "label": "Product Code",
          "width": "125px"
      },
      {
          "key": "ProductName",
          "label": "Product Name",
          "width": "210px"
      },
      {
          "key": "Category",
          "label": "Category",
          "type": "badge",
          "width": "130px"
      },
      {
          "key": "Price",
          "label": "Price",
          "type": "currency",
          "width": "115px"
      },
      {
          "key": "StockQuantity",
          "label": "Stock Qty",
          "type": "number",
          "width": "100px"
      },
      {
          "key": "IsActive",
          "label": "Status",
          "type": "status",
          "width": "90px"
      }
  ];

  products: Product[] = [];
  filteredProducts: Product[] = [];
  selectedRowId: number | null = null;
  showForm: boolean = false;
  isEditMode: boolean = false;
  loading: boolean = false;
  error: string = '';
  success: string = '';
  searchTerm: string = '';
  isFormFilled: boolean = false;

  productForm!: FormGroup;
  categories: string[] = ['FERTILIZER', 'PESTICIDE', 'SEED', 'PUMP', 'Electronics', 'Furniture', 'Clothing', 'Food', 'Books', 'Office Supplies', 'Other'];
  titles: any[] = [];
  groups: any[] = [];
  mfgs: any[] = [];
  hsnList: any[] = [];
  units: any[] = [];

  constructor(
    private fb: FormBuilder,
    private productsService: ProductsService,
    private catalogService: ProductCatalogService,
    private unitService: UnitService,
    private router: Router
  ) {}

  ngOnInit(): void {
    this.initForm();
    this.loadProducts();
    this.catalogService.getTitlesAll().subscribe({ next: r => this.titles = r.data || [] });
    this.catalogService.getGroupsAll().subscribe({ next: r => this.groups = r.data || [] });
    this.catalogService.getMfgAll().subscribe({ next: r => this.mfgs = r.data || [] });
    this.catalogService.getHsnAll().subscribe({ next: r => this.hsnList = r.data || [] });
    this.unitService.getAll().subscribe({ next: r => this.units = r.data || [] });
  }

  initForm(): void {
    this.productForm = this.fb.group({
      ProductCode: ['', [Validators.required]],
      ProductName: ['', [Validators.required]],
      Category: ['', [Validators.required]],
      Price: [0, [Validators.required, Validators.min(0)]],
      StockQuantity: [0, [Validators.required, Validators.min(0)]],
      Alias: [''],
      TitleID: [null],
      GroupID: [null],
      MfgID: [null],
      HSNCode: [''],
      GSTRate: [0],
      PackUnitID: [null],
      PackSize: [1],
      StockUnitID: [null],
      StockPack: [1],
      CaseQty: [1],
      OrderOn: ['Case'],
      OrderQty: [1],
      MinResQty: [0],
      PurchaseRate: [0],
      MRP: [0],
      MFMSId: [''],
      IsActive: [true],
      Remarks: ['']
    });
  }

  loadProducts(): void {
    this.loading = true;
    this.productsService.getAll().subscribe({
      next: (data) => {
        this.products = data;
        this.filteredProducts = [...this.products];
        this.loading = false;
      },
      error: (err) => {
        this.error = 'Failed to load products. Please try again.';
        this.loading = false;
        console.error(err);
      }
    });
  }

  toggleForm(): void {
    if (this.showForm) {
      this.showForm = false;
      this.isEditMode = false;
      this.productForm.reset({ IsActive: true, Price: 0, StockQuantity: 0 });
      this.selectedRowId = null;
    } else {
      this.showForm = true;
      this.isEditMode = false;
      this.productForm.reset({ IsActive: true, Price: 0, StockQuantity: 0 });
      this.selectedRowId = null;
    }
  }

  onSubmit(): void {
    if (this.productForm.invalid) {
      Object.keys(this.productForm.controls).forEach(key => {
        const control = this.productForm.get(key);
        control?.markAsTouched();
      });
      return;
    }

    const formData = this.productForm.value;

    if (this.isEditMode && this.selectedRowId) {
      this.productsService.update(this.selectedRowId, formData).subscribe({
        next: () => {
          this.success = 'Product updated successfully!';
          this.loadProducts();
          this.toggleForm();
        },
        error: (err) => {
          this.error = 'Failed to update product. Please try again.';
          console.error(err);
        }
      });
    } else {
      this.productsService.create(formData).subscribe({
        next: () => {
          this.success = 'Product created successfully!';
          this.loadProducts();
          this.toggleForm();
        },
        error: (err) => {
          this.error = 'Failed to create product. Please try again.';
          console.error(err);
        }
      });
    }
  }

  editProduct(product: Product): void {
    this.selectedRowId = product.ProductID || null;
    this.isEditMode = true;
    this.showForm = true;
    this.productForm.patchValue({
      ProductCode: product.ProductCode,
      ProductName: product.ProductName,
      Category: product.Category,
      Price: product.Price,
      StockQuantity: product.StockQuantity,
      Alias: (product as any).Alias || '',
      TitleID: (product as any).TitleID || null,
      GroupID: (product as any).GroupID || null,
      MfgID: (product as any).MfgID || null,
      HSNCode: (product as any).HSNCode || '',
      GSTRate: Number((product as any).GSTRate || 0),
      PackUnitID: (product as any).PackUnitID || null,
      PackSize: Number((product as any).PackSize || 1),
      StockUnitID: (product as any).StockUnitID || null,
      StockPack: Number((product as any).StockPack || 1),
      CaseQty: Number((product as any).CaseQty || 1),
      OrderOn: (product as any).OrderOn || 'Case',
      OrderQty: Number((product as any).OrderQty || 1),
      MinResQty: Number((product as any).MinResQty || 0),
      PurchaseRate: Number((product as any).PurchaseRate || 0),
      MRP: Number((product as any).MRP || 0),
      MFMSId: (product as any).MFMSId || '',
      IsActive: product.IsActive,
      Remarks: product.Remarks || ''
    });
  }

  deleteProduct(id: number): void {
    if (confirm('Are you sure you want to delete this product?')) {
      this.productsService.delete(id).subscribe({
        next: () => {
          this.success = 'Product deleted successfully!';
          this.loadProducts();
          if (this.selectedRowId === id) {
            this.selectedRowId = null;
          }
        },
        error: (err) => {
          this.error = 'Failed to delete product. Please try again.';
          console.error(err);
        }
      });
    }
  }

  deleteSelected(): void {
    if (this.selectedRowId) {
      this.deleteProduct(this.selectedRowId);
    }
  }

  selectRow(id: number): void {
    this.selectedRowId = this.selectedRowId === id ? null : id;
  }

  onEdit(): void {
    if (this.selectedRowId) {
      const product = this.products.find(p => p.ProductID === this.selectedRowId);
      if (product) {
        this.editProduct(product);
      }
    }
  }

  applyFilter(): void {
    if (!this.searchTerm.trim()) {
      this.filteredProducts = [...this.products];
      return;
    }
    const term = this.searchTerm.toLowerCase().trim();
    this.filteredProducts = this.products.filter(p =>
      p.ProductCode.toLowerCase().includes(term) ||
      p.ProductName.toLowerCase().includes(term) ||
      p.Category.toLowerCase().includes(term)
    );
  }

  onTitlePick(titleId: number | null): void {
    this.productForm.patchValue({ TitleID: titleId });
    const t = this.titles.find(x => x.TitleID === titleId);
    if (t) {
      this.productForm.patchValue({
        GroupID: t.GroupID || this.productForm.value.GroupID,
        Category: t.GroupName || this.productForm.value.Category,
        HSNCode: t.HSNCode || this.productForm.value.HSNCode,
        GSTRate: Number(t.GSTRate || this.productForm.value.GSTRate || 0)
      });
    }
  }

  onGroupPick(groupId: number | null): void {
    const g = this.groups.find(x => x.GroupID === groupId);
    this.productForm.patchValue({
      GroupID: groupId,
      Category: g ? g.GroupName : this.productForm.value.Category,
      HSNCode: !this.productForm.value.HSNCode && g?.HSNCode ? g.HSNCode : this.productForm.value.HSNCode,
      GSTRate: !this.productForm.value.GSTRate && g?.GSTRate ? Number(g.GSTRate) : this.productForm.value.GSTRate
    });
  }

  onHsnPick(code: string | null): void {
    const h = this.hsnList.find(x => x.HSNCode === code);
    this.productForm.patchValue({
      HSNCode: code || '',
      GSTRate: h ? Number(h.GSTRate || 0) : this.productForm.value.GSTRate
    });
  }

  onPrint(): void {
    window.print();
  }

  onAttach(): void {
    alert('Attach file functionality will be implemented soon.');
  }

  onConfirm(): void {
    // Add new record: save then confirm
    if (this.showForm && this.selectedRowId === -1) {
      if (this.productForm.invalid) {
        Object.keys(this.productForm.controls).forEach(key => {
          this.productForm.get(key)?.markAsTouched();
        });
        this.error = 'Please fill all required fields before confirming';
        setTimeout(() => this.error = '', 3000);
        return;
      }

      this.loading = true;
      const formData = this.productForm.value;
      this.productsService.create(formData).subscribe({
        next: (product: any) => {
          const newId = product && product.ProductID ? product.ProductID : null;
          if (newId) {
            this.selectedRowId = newId;
            this.productsService.confirm(newId).subscribe({
              next: () => {
                this.loading = false;
                this.success = 'Product created and confirmed successfully!';
                this.isFormFilled = true;
                this.loadProducts();
                setTimeout(() => {
                  this.success = '';
                  this.toggleForm();
                  this.selectedRowId = null;
                  this.isFormFilled = false;
                }, 2000);
              },
              error: (err: any) => {
                this.loading = false;
                this.success = 'Product created successfully!';
                this.isFormFilled = true;
                this.loadProducts();
                setTimeout(() => {
                  this.success = '';
                  this.toggleForm();
                  this.selectedRowId = null;
                  this.isFormFilled = false;
                }, 3000);
                console.error('Confirm error:', err);
              }
            });
          } else {
            this.loading = false;
            this.success = 'Product created successfully!';
            this.loadProducts();
            setTimeout(() => {
              this.success = '';
              this.toggleForm();
            }, 1500);
          }
        },
        error: (err: any) => {
          this.loading = false;
          this.error = err.error?.message || 'Failed to create product. Please try again.';
          setTimeout(() => this.error = '', 3000);
          console.error(err);
        }
      });
    } else if (this.showForm && this.isEditMode && this.selectedRowId) {
      // Edit mode: update then confirm
      if (this.productForm.invalid) {
        Object.keys(this.productForm.controls).forEach(key => {
          this.productForm.get(key)?.markAsTouched();
        });
        this.error = 'Please fill all required fields before confirming';
        setTimeout(() => this.error = '', 3000);
        return;
      }

      this.loading = true;
      const formData = this.productForm.value;
      this.productsService.update(this.selectedRowId, formData).subscribe({
        next: () => {
          this.productsService.confirm(this.selectedRowId!).subscribe({
            next: () => {
              this.loading = false;
              this.success = 'Product updated and confirmed successfully!';
              this.isFormFilled = true;
              this.loadProducts();
              setTimeout(() => {
                this.success = '';
                this.toggleForm();
                this.selectedRowId = null;
                this.isFormFilled = false;
              }, 2000);
            },
            error: (err: any) => {
              this.loading = false;
              this.success = 'Product updated successfully!';
              this.isFormFilled = true;
              this.loadProducts();
              setTimeout(() => {
                this.success = '';
                this.toggleForm();
                this.selectedRowId = null;
                this.isFormFilled = false;
              }, 3000);
              console.error('Confirm error:', err);
            }
          });
        },
        error: (err: any) => {
          this.loading = false;
          this.error = err.error?.message || 'Failed to update product. Please try again.';
          setTimeout(() => this.error = '', 3000);
          console.error(err);
        }
      });
    } else if (this.selectedRowId && this.selectedRowId > 0 && !this.showForm) {
      // Confirm an existing saved record
      this.loading = true;
      const productId = this.selectedRowId;
      this.productsService.confirm(productId).subscribe({
        next: () => {
          this.loading = false;
          this.success = `Record ${productId} confirmed successfully!`;
          this.isFormFilled = true;
          this.loadProducts();
          setTimeout(() => {
            this.success = '';
            this.selectedRowId = null;
            this.isFormFilled = false;
          }, 2000);
        },
        error: (err: any) => {
          this.loading = false;
          this.error = err.error?.message || 'Failed to confirm product. Please try again.';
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
    this.showForm = false;
    this.isEditMode = false;
    this.productForm.reset({ IsActive: true, Price: 0, StockQuantity: 0 });
    this.selectedRowId = null;
    this.isFormFilled = false;
    this.success = 'Undo successful - changes reverted';
    setTimeout(() => this.success = '', 3000);
  }

  onClose(): void {
    this.showForm = false;
    this.isEditMode = false;
    this.productForm.reset({ IsActive: true, Price: 0, StockQuantity: 0 });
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
