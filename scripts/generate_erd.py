#!/usr/bin/env python3
"""
Generate ER Diagram for Soko Marketplace Database.
Uses matplotlib to draw a clean entity-relationship diagram.
Output: ../assets/erd_diagram.png
"""

import matplotlib.pyplot as plt
import matplotlib.patches as mpatches
import os

fig, ax = plt.subplots(1, 1, figsize=(14, 10))
ax.set_xlim(0, 14)
ax.set_ylim(0, 10)
ax.axis('off')
ax.set_title('Soko Marketplace — Entity Relationship Diagram', fontsize=16, fontweight='bold', pad=20)

# Colour palette
header_bg   = '#2c3e50'
table_bg    = '#ecf0f1'
pk_color    = '#e74c3c'
fk_color    = '#3498db'
text_color  = '#2c3e50'

def draw_table(ax, x, y, width, height, title, columns, pk_cols=None, fk_cols=None):
    """Draw a table with header and rows. pk_cols/fk_cols are lists of column names."""
    if pk_cols is None:
        pk_cols = []
    if fk_cols is None:
        fk_cols = []

    # Header background
    rect = mpatches.FancyBboxPatch((x, y), width, height, boxstyle="round,pad=0.05",
                                     facecolor=header_bg, edgecolor='black', linewidth=1.5)
    ax.add_patch(rect)
    ax.text(x + width/2, y + height - 0.2, title, ha='center', va='top',
            fontsize=11, fontweight='bold', color='white')

    # Column rows
    row_h = (height - 0.6) / len(columns)
    for i, col in enumerate(columns):
        cy = y + height - 0.6 - (i * row_h)
        # Alternate row shading
        bg = '#f8f9fa' if i % 2 == 0 else '#e9ecef'
        rect_row = mpatches.FancyBboxPatch((x + 0.05, cy - row_h + 0.05),
                                            width - 0.1, row_h - 0.05,
                                            boxstyle="round,pad=0.02",
                                            facecolor=bg, edgecolor='none')
        ax.add_patch(rect_row)

        # Determine column prefix
        col_name = col
        prefix = '  '
        color = text_color
        if col_name in pk_cols:
            prefix = 'PK '
            color = pk_color
        elif col_name in fk_cols:
            prefix = 'FK '
            color = fk_color

        ax.text(x + 0.15, cy - row_h/2, f'{prefix}{col_name}', ha='left', va='center',
                fontsize=8.5, fontfamily='monospace', color=color)


# --- Vendors Table ---
vendors_cols = [
    'vendor_id*', 'vendor_name', 'email', 'phone', 'country', 'city',
    'join_date', 'account_status', 'tier', 'shipping_fee',
    'commission_rate', 'total_products', 'rating'
]
vp = ['vendor_id']  # primary keys
vf = []             # foreign keys
draw_table(ax, 0.5, 4.5, 3.8, 4.4, 'vendors', vendors_cols, pk_cols=vp, fk_cols=vf)

# --- Products Table ---
products_cols = [
    'product_id*', 'vendor_id+', 'product_name', 'category', 'subcategory',
    'unit_price', 'stock_quantity', 'listed_date', 'product_status',
    'weight_kg', 'rating'
]
pp = ['product_id']
pf = ['vendor_id']
draw_table(ax, 5.5, 5.0, 4.2, 4.0, 'products', products_cols, pk_cols=pp, fk_cols=pf)

# --- Orders Table ---
orders_cols = [
    'order_id*', 'product_id+', 'vendor_id+', 'customer_name',
    'customer_email', 'quantity', 'unit_price_paid', 'order_date',
    'order_status', 'payment_method', 'shipping_city',
    'shipping_fee', 'discount_applied'
]
op = ['order_id']
of_ = ['product_id', 'vendor_id']
draw_table(ax, 11.0, 4.2, 4.0, 4.8, 'orders', orders_cols, pk_cols=op, fk_cols=of_)


# --- Relationship lines ---
def draw_relation(ax, x1, y1, x2, y2, label, flip=False):
    """Draw a line with arrow/crow's foot representation."""
    ax.annotate('', xy=(x2, y2), xytext=(x1, y1),
                arrowprops=dict(arrowstyle='->', color='#7f8c8d', lw=2,
                                connectionstyle='arc3,rad=0.08'))
    midx, midy = (x1 + x2) / 2, (y1 + y2) / 2
    offset = -0.3 if flip else 0.3
    ax.text(midx, midy + offset, label, ha='center', va='center',
            fontsize=9, fontweight='bold', color='#7f8c8d',
            bbox=dict(boxstyle='round,pad=0.2', facecolor='white', edgecolor='#7f8c8d', alpha=0.9))


# Vendor -> Products (1 to many)
draw_relation(ax, 4.3, 7.5, 5.5, 7.5, '1         N', flip=False)
# Vendor -> Orders (1 to many)
draw_relation(ax, 4.3, 5.0, 11.0, 5.0, '1                 N', flip=True)
# Products -> Orders (1 to many)
draw_relation(ax, 9.7, 5.5, 11.0, 6.0, '1        N', flip=False)


# --- Legend ---
legend_y = 1.8
ax.text(0.5, legend_y, 'Legenda:', fontsize=10, fontweight='bold')
ax.text(0.5, legend_y - 0.3, 'PK   = Primary Key', fontsize=9, color=pk_color, fontfamily='monospace')
ax.text(0.5, legend_y - 0.6, 'FK   = Foreign Key', fontsize=9, color=fk_color, fontfamily='monospace')
ax.text(0.5, legend_y - 0.9, '* = PK    + = FK', fontsize=9, color=text_color, fontfamily='monospace')

# Save
out_path = os.path.join(os.path.dirname(__file__), '..', 'assets', 'erd_diagram.png')
os.makedirs(os.path.dirname(out_path), exist_ok=True)
plt.tight_layout()
plt.savefig(out_path, dpi=150, bbox_inches='tight')
print(f'[OK] ERD saved to {out_path}')
