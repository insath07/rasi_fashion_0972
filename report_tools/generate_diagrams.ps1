$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$OutputDir = Join-Path (Split-Path $PSScriptRoot -Parent) 'report_assets\diagrams'
New-Item -ItemType Directory -Force -Path $OutputDir | Out-Null

$script:Black = [System.Drawing.Color]::FromArgb(25, 25, 25)
$script:DarkGray = [System.Drawing.Color]::FromArgb(80, 80, 80)
$script:MidGray = [System.Drawing.Color]::FromArgb(190, 190, 190)
$script:LightGray = [System.Drawing.Color]::FromArgb(242, 242, 242)
$script:White = [System.Drawing.Color]::White
$script:TitleFont = New-Object System.Drawing.Font('Times New Roman', 20, [System.Drawing.FontStyle]::Bold)
$script:HeadingFont = New-Object System.Drawing.Font('Times New Roman', 14, [System.Drawing.FontStyle]::Bold)
$script:BodyFont = New-Object System.Drawing.Font('Times New Roman', 10.5, [System.Drawing.FontStyle]::Regular)
$script:SmallFont = New-Object System.Drawing.Font('Times New Roman', 9, [System.Drawing.FontStyle]::Regular)
$script:Pen = New-Object System.Drawing.Pen($script:Black, 3)
$script:ThinPen = New-Object System.Drawing.Pen($script:DarkGray, 2)
$script:TextBrush = New-Object System.Drawing.SolidBrush($script:Black)
$script:GrayBrush = New-Object System.Drawing.SolidBrush($script:LightGray)
$script:WhiteBrush = New-Object System.Drawing.SolidBrush($script:White)

function New-Canvas([string]$Title) {
    $bitmap = New-Object System.Drawing.Bitmap(1800, 1000)
    $bitmap.SetResolution(150, 150)
    $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
    $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $graphics.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
    $graphics.Clear($script:White)
    $graphics.DrawString($Title, $script:TitleFont, $script:TextBrush, 45, 28)
    $graphics.DrawLine($script:Pen, 45, 78, 1755, 78)
    return @{ Bitmap = $bitmap; Graphics = $graphics }
}

function Draw-Box($Graphics, [float]$X, [float]$Y, [float]$W, [float]$H, [string]$Title, [string[]]$Lines, [bool]$Emphasis = $false) {
    $fill = if ($Emphasis) { $script:GrayBrush } else { $script:WhiteBrush }
    $Graphics.FillRectangle($fill, $X, $Y, $W, $H)
    $Graphics.DrawRectangle($script:Pen, $X, $Y, $W, $H)
    $titleFormat = New-Object System.Drawing.StringFormat
    $titleFormat.Alignment = [System.Drawing.StringAlignment]::Center
    $titleFormat.LineAlignment = [System.Drawing.StringAlignment]::Center
    $titleRect = [System.Drawing.RectangleF]::new($X + 8, $Y + 5, $W - 16, 42)
    $Graphics.DrawString($Title, $script:HeadingFont, $script:TextBrush, $titleRect, $titleFormat)
    if ($Lines.Count -gt 0) {
        $Graphics.DrawLine($script:ThinPen, $X, $Y + 50, $X + $W, $Y + 50)
        $body = [string]::Join("`n", $Lines)
        $bodyRect = [System.Drawing.RectangleF]::new($X + 14, $Y + 60, $W - 28, $H - 68)
        $Graphics.DrawString($body, $script:BodyFont, $script:TextBrush, $bodyRect)
    }
    $titleFormat.Dispose()
}

function Draw-EllipseNode($Graphics, [float]$X, [float]$Y, [float]$W, [float]$H, [string]$Text, [bool]$Emphasis = $false) {
    $fill = if ($Emphasis) { $script:GrayBrush } else { $script:WhiteBrush }
    $Graphics.FillEllipse($fill, $X, $Y, $W, $H)
    $Graphics.DrawEllipse($script:Pen, $X, $Y, $W, $H)
    $format = New-Object System.Drawing.StringFormat
    $format.Alignment = [System.Drawing.StringAlignment]::Center
    $format.LineAlignment = [System.Drawing.StringAlignment]::Center
    $nodeRect = [System.Drawing.RectangleF]::new($X + 10, $Y + 6, $W - 20, $H - 12)
    $Graphics.DrawString($Text, $script:HeadingFont, $script:TextBrush, $nodeRect, $format)
    $format.Dispose()
}

function Draw-Arrow($Graphics, [float]$X1, [float]$Y1, [float]$X2, [float]$Y2, [string]$Label = '') {
    $Graphics.DrawLine($script:Pen, $X1, $Y1, $X2, $Y2)
    $angle = [Math]::Atan2($Y2 - $Y1, $X2 - $X1)
    $size = 16
    $p1 = [System.Drawing.PointF]::new($X2, $Y2)
    $p2 = [System.Drawing.PointF]::new(($X2 - $size * [Math]::Cos($angle - 0.55)), ($Y2 - $size * [Math]::Sin($angle - 0.55)))
    $p3 = [System.Drawing.PointF]::new(($X2 - $size * [Math]::Cos($angle + 0.55)), ($Y2 - $size * [Math]::Sin($angle + 0.55)))
    $Graphics.FillPolygon($script:TextBrush, [System.Drawing.PointF[]]@($p1, $p2, $p3))
    if ($Label) {
        $mx = ($X1 + $X2) / 2
        $my = ($Y1 + $Y2) / 2
        $Graphics.FillRectangle($script:WhiteBrush, $mx - 65, $my - 15, 130, 30)
        $format = New-Object System.Drawing.StringFormat
        $format.Alignment = [System.Drawing.StringAlignment]::Center
        $labelRect = [System.Drawing.RectangleF]::new($mx - 65, $my - 13, 130, 28)
        $Graphics.DrawString($Label, $script:SmallFont, $script:TextBrush, $labelRect, $format)
        $format.Dispose()
    }
}

function Draw-LineLabel($Graphics, [float]$X1, [float]$Y1, [float]$X2, [float]$Y2, [string]$Label) {
    $Graphics.DrawLine($script:ThinPen, $X1, $Y1, $X2, $Y2)
    $mx = ($X1 + $X2) / 2
    $my = ($Y1 + $Y2) / 2
    $Graphics.FillRectangle($script:WhiteBrush, $mx - 55, $my - 13, 110, 26)
    $format = New-Object System.Drawing.StringFormat
    $format.Alignment = [System.Drawing.StringAlignment]::Center
    $labelRect = [System.Drawing.RectangleF]::new($mx - 55, $my - 11, 110, 24)
    $Graphics.DrawString($Label, $script:SmallFont, $script:TextBrush, $labelRect, $format)
    $format.Dispose()
}

function Save-Canvas($Canvas, [string]$Name) {
    $path = Join-Path $OutputDir ($Name + '.png')
    $Canvas.Bitmap.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
    $Canvas.Graphics.Dispose()
    $Canvas.Bitmap.Dispose()
    Write-Output $path
}

# 1. System architecture
$c = New-Canvas 'System Architecture Diagram'
$g = $c.Graphics
Draw-Box $g 90 135 300 150 'Presentation' @('Blade templates', 'Responsive CSS', 'JavaScript / Chart.js') $false
Draw-Box $g 500 135 300 150 'HTTP Layer' @('Laravel routes', 'CSRF middleware', 'auth + role middleware') $true
Draw-Box $g 910 135 300 150 'Application' @('13 controllers', 'OrderService', 'InventoryService') $false
Draw-Box $g 1320 135 300 150 'Domain' @('11 Eloquent models', 'Relationships', 'Validation rules') $true
Draw-Arrow $g 390 210 500 210 'requests'
Draw-Arrow $g 800 210 910 210 'dispatch'
Draw-Arrow $g 1210 210 1320 210 'ORM'
Draw-Box $g 320 430 350 180 'MySQL Database' @('erp_0972', '11 relational tables', 'InnoDB foreign keys') $true
Draw-Box $g 725 430 350 180 'Public Storage' @('Product images', 'Uploaded shop logo', 'Laravel public disk') $false
Draw-Box $g 1130 430 350 180 'Browser Services' @('Chart.js 4.4.3', 'SweetAlert2', 'Google Fonts / icons') $false
Draw-Arrow $g 1390 285 500 430 'SQL via Eloquent'
Draw-Arrow $g 1090 285 900 430 'file uploads'
Draw-Arrow $g 240 285 1305 430 'CDN assets'
Draw-Box $g 500 735 800 150 'Deployment Boundary' @('PHP 8.3+ / Laravel 13.17.0  |  Apache or artisan server  |  MySQL / MariaDB  |  session files') $true
Draw-Arrow $g 495 610 700 735 'persistence'
Draw-Arrow $g 900 610 900 735 'filesystem'
Save-Canvas $c '01-system-architecture'

# 2. ER diagram
$c = New-Canvas 'Entity-Relationship Diagram'
$g = $c.Graphics
$nodes = @{
    users = @(60, 130, 300, 170); categories = @(420, 130, 300, 170); products = @(780, 130, 300, 170); customers = @(1140, 130, 300, 170); settings = @(1500, 130, 240, 170)
    suppliers = @(60, 420, 300, 170); purchase_items = @(420, 420, 300, 170); inventory_logs = @(780, 420, 300, 170); orders = @(1140, 420, 300, 170); payments = @(1500, 420, 240, 170)
    order_items = @(960, 735, 360, 170)
}
Draw-LineLabel $g 720 215 780 215 '1 : many'
Draw-LineLabel $g 1080 215 1140 505 'product sales'
Draw-LineLabel $g 1290 300 1290 420 '1 : many'
Draw-LineLabel $g 1440 505 1500 505 '1 : many'
Draw-LineLabel $g 1080 505 1140 820 'product items'
Draw-LineLabel $g 1140 590 1140 735 '1 : many'
Draw-LineLabel $g 360 505 420 505 '1 : many'
Draw-LineLabel $g 720 505 780 505 'stock log'
Draw-LineLabel $g 210 300 570 420 'created by'
Draw-LineLabel $g 360 215 1140 505 'created by'
Draw-LineLabel $g 360 230 1500 505 'created by'
Draw-Box $g $nodes.users[0] $nodes.users[1] $nodes.users[2] $nodes.users[3] 'users' @('PK id', 'name, email (UQ)', 'role, status') $true
Draw-Box $g $nodes.categories[0] $nodes.categories[1] $nodes.categories[2] $nodes.categories[3] 'categories' @('PK id', 'category_name', 'status') $false
Draw-Box $g $nodes.products[0] $nodes.products[1] $nodes.products[2] $nodes.products[3] 'products' @('PK id', 'FK category_id', 'price, stock_quantity') $true
Draw-Box $g $nodes.customers[0] $nodes.customers[1] $nodes.customers[2] $nodes.customers[3] 'customers' @('PK id', 'name, phone, email', 'address, city') $false
Draw-Box $g $nodes.settings[0] $nodes.settings[1] $nodes.settings[2] $nodes.settings[3] 'settings' @('PK id', 'shop identity', 'theme / stock limit') $true
Draw-Box $g $nodes.suppliers[0] $nodes.suppliers[1] $nodes.suppliers[2] $nodes.suppliers[3] 'suppliers' @('PK id', 'contact / company', 'status') $false
Draw-Box $g $nodes.purchase_items[0] $nodes.purchase_items[1] $nodes.purchase_items[2] $nodes.purchase_items[3] 'purchase_items' @('PK id', 'FK supplier_id', 'FK product_id') $true
Draw-Box $g $nodes.inventory_logs[0] $nodes.inventory_logs[1] $nodes.inventory_logs[2] $nodes.inventory_logs[3] 'inventory_logs' @('PK id', 'FK product_id', 'movement / balance') $false
Draw-Box $g $nodes.orders[0] $nodes.orders[1] $nodes.orders[2] $nodes.orders[3] 'orders' @('PK id', 'FK customer_id', 'FK created_by') $true
Draw-Box $g $nodes.payments[0] $nodes.payments[1] $nodes.payments[2] $nodes.payments[3] 'payments' @('PK id', 'FK order/customer', 'amount / status') $false
Draw-Box $g $nodes.order_items[0] $nodes.order_items[1] $nodes.order_items[2] $nodes.order_items[3] 'order_items' @('PK id', 'FK order_id', 'FK product_id, qty') $true
Save-Canvas $c '02-er-diagram'

# 3. Use case diagram
$c = New-Canvas 'Use Case Diagram'
$g = $c.Graphics
Draw-Box $g 70 180 240 140 'Administrator' @('Owner-level access', 'active account') $true
Draw-Box $g 70 650 240 140 'Staff Member' @('Operational access', 'active account') $true
$useCases = @(
    @(470, 125, 330, 90, 'Authenticate / Logout'), @(930, 125, 330, 90, 'View Dashboard'), @(1380, 125, 330, 90, 'Switch Theme'),
    @(470, 300, 330, 90, 'Manage Products'), @(930, 300, 330, 90, 'Manage Customers'), @(1380, 300, 330, 90, 'Manage Orders / Invoice'),
    @(470, 475, 330, 90, 'Use POS / Receipt'), @(930, 475, 330, 90, 'Adjust Inventory'), @(1380, 475, 330, 90, 'View Product Catalogue'),
    @(470, 650, 330, 90, 'Categories / Suppliers'), @(930, 650, 330, 90, 'Purchases / Payments'), @(1380, 650, 330, 90, 'Reports / Settings')
)
foreach ($u in $useCases) { Draw-EllipseNode $g $u[0] $u[1] $u[2] $u[3] $u[4] $false }
foreach ($target in @(@(470,170),@(930,170),@(1380,170),@(470,345),@(930,345),@(1380,345),@(470,520),@(930,520),@(1380,520),@(470,695),@(930,695),@(1380,695))) { $g.DrawLine($script:ThinPen, 310, 250, $target[0], $target[1]) }
foreach ($target in @(@(470,170),@(930,170),@(1380,170),@(930,345),@(1380,345),@(470,520),@(930,520),@(1380,520))) { $g.DrawLine($script:ThinPen, 310, 720, $target[0], $target[1]) }
$g.DrawString('Admin-only use cases', $script:SmallFont, $script:TextBrush, 1060, 770)
Save-Canvas $c '03-use-case-diagram'

# 4. Activity diagram
$c = New-Canvas 'Order and POS Activity Diagram'
$g = $c.Graphics
Draw-EllipseNode $g 730 105 340 80 'Start / Login' $true
Draw-Arrow $g 900 185 900 240
Draw-Box $g 700 240 400 100 'Authenticate' @('Validate email, password and active status') $false
Draw-Arrow $g 900 340 900 390
Draw-EllipseNode $g 700 390 400 100 'Select Order or POS workflow' $true
Draw-Arrow $g 700 440 485 440 'Order'
Draw-Arrow $g 1100 440 1315 440 'POS'
Draw-Box $g 190 390 300 145 'Enter Order Details' @('customer and items', 'status / payment', 'discount / delivery') $false
Draw-Box $g 1315 390 300 145 'Build cashier cart' @('cash, tax input, discount', 'walk-in or customer') $false
Draw-Arrow $g 340 535 610 635 'submit'
Draw-Arrow $g 1465 535 1190 635 'submit'
Draw-EllipseNode $g 610 590 580 100 'Validate request and available stock' $true
Draw-Arrow $g 900 690 900 745
Draw-Box $g 660 745 480 120 'Database Transaction' @('Create order + lines', 'reduce stock and write inventory log') $false
Draw-Arrow $g 660 805 430 805 'order'
Draw-Arrow $g 1140 805 1370 805 'POS'
Draw-EllipseNode $g 210 850 440 85 'Order detail / invoice' $true
Draw-EllipseNode $g 1150 850 440 85 'Payment + thermal receipt' $true
Save-Canvas $c '04-activity-diagram'

# 5. Navigation flow
$c = New-Canvas 'Navigation Flow Diagram'
$g = $c.Graphics
Draw-Box $g 70 130 280 125 'Guest Area' @('Login', 'Staff registration') $true
Draw-Arrow $g 350 190 520 190 'authenticated'
Draw-Box $g 520 120 420 145 'Application Shell' @('Sidebar + top bar', 'theme toggle + logout') $false
Draw-Arrow $g 730 265 730 360
Draw-Box $g 140 360 500 210 'Shared: Admin and Staff' @('Dashboard', 'Products (staff read-only)', 'Customers', 'Orders + Invoice', 'POS + Receipt', 'Inventory') $true
Draw-Box $g 820 360 500 210 'Administrator Only' @('Categories', 'Suppliers', 'Purchases', 'Payments', 'Reports + CSV', 'Settings') $true
Draw-Arrow $g 640 465 820 465 'role gate'
Draw-Box $g 1400 360 300 210 'Print Views' @('Tax invoice HTML', 'POS thermal receipt', 'browser print') $false
Draw-Arrow $g 640 510 1400 430 'orders'
Draw-Arrow $g 640 540 1400 520 'POS'
Draw-Box $g 520 730 800 140 'Persistent Navigation State' @('Active route highlighting  |  pagination / query filters  |  responsive sidebar  |  localStorage theme') $false
Draw-Arrow $g 730 570 730 730
Draw-Arrow $g 1070 570 1070 730
Save-Canvas $c '05-navigation-flow'

# 6. Database relationship diagram
$c = New-Canvas 'Database Relationship and Stock Integrity Diagram'
$g = $c.Graphics
Draw-Box $g 70 135 300 150 'Users' @('creates orders', 'creates payments', 'creates purchase/log entries') $true
Draw-Box $g 500 135 300 150 'Customers' @('owns orders', 'owns payments', 'deletion restricted by orders') $false
Draw-Box $g 930 135 300 150 'Orders' @('status / totals', 'stock_reduced flag', 'cascade payment/items') $true
Draw-Box $g 1360 135 300 150 'Order Items' @('product, quantity', 'captured price', 'cascade on order delete') $false
Draw-Arrow $g 370 210 930 210 'created_by'
Draw-Arrow $g 800 210 930 210 'customer_id'
Draw-Arrow $g 1230 210 1360 210 '1 : many'
Draw-Box $g 70 430 300 150 'Categories' @('groups products', 'category null on delete') $false
Draw-Box $g 500 430 300 150 'Products' @('price + current stock', 'restrict if sold', 'image path') $true
Draw-Box $g 930 430 300 150 'Inventory Logs' @('sale / purchase / return', 'quantity delta', 'stock_after audit') $false
Draw-Box $g 1360 430 300 150 'Payments' @('order + customer', 'method / amount', 'syncs order payment state') $true
Draw-Arrow $g 370 505 500 505 '1 : many'
Draw-Arrow $g 800 505 930 505 '1 : many'
Draw-Arrow $g 1360 505 1230 260 'order_id'
Draw-Arrow $g 1360 535 800 260 'customer_id'
Draw-Box $g 300 735 320 150 'Suppliers' @('supplier identity', 'active/inactive') $false
Draw-Box $g 750 735 320 150 'Purchase Items' @('supplier + product', 'quantity + cost', 'purchase date') $true
Draw-Box $g 1200 735 320 150 'Settings' @('single shop record', 'currency / threshold', 'logo / invoice footer') $false
Draw-Arrow $g 620 810 750 810 '1 : many'
Draw-Arrow $g 910 735 650 580 'stock increase'
Save-Canvas $c '06-database-relationships'

# 7. Business workflow
$c = New-Canvas 'End-to-End Business Workflow Diagram'
$g = $c.Graphics
Draw-Box $g 55 160 230 130 'Supplier' @('fashion stock source') $false
Draw-Arrow $g 285 225 365 225
Draw-Box $g 365 160 250 130 'Purchase Entry' @('quantity + cost', 'admin only') $true
Draw-Arrow $g 615 225 695 225
Draw-Box $g 695 160 260 130 'Inventory' @('increase stock', 'movement audit') $false
Draw-Arrow $g 955 225 1035 225
Draw-Box $g 1035 160 260 130 'Catalogue' @('active products', 'price + availability') $true
Draw-Arrow $g 1295 225 1375 225
Draw-Box $g 1375 160 360 130 'Order / POS Sale' @('customer or walk-in', 'confirmed stock reduction') $false
Draw-Box $g 1375 435 360 130 'Payment' @('cash / card / bank / online', 'paid or partially paid') $true
Draw-Arrow $g 1555 290 1555 435
Draw-Box $g 925 435 300 130 'Invoice / Receipt' @('tax invoice view', '80 mm POS receipt') $false
Draw-Arrow $g 1375 500 1225 500
Draw-Box $g 475 435 300 130 'Customer History' @('orders and payments', 'contact details') $true
Draw-Arrow $g 925 500 775 500
Draw-Box $g 55 435 270 130 'Reports' @('sales, products, stock', 'orders, customers, payments') $false
Draw-Arrow $g 475 500 325 500
Draw-Arrow $g 825 290 190 435 'inventory data'
Draw-Arrow $g 1555 565 190 565 'transaction data'
Draw-Box $g 475 735 820 145 'Management Feedback Loop' @('Dashboard KPIs and charts inform purchasing, stock adjustment, customer service, and operational settings.') $true
Draw-Arrow $g 190 565 650 735
Save-Canvas $c '07-business-workflow'

# 8. Context diagram
$c = New-Canvas 'System Context Diagram'
$g = $c.Graphics
Draw-EllipseNode $g 620 330 560 270 'Rasi Business Suite ERP' $true
Draw-Box $g 70 150 330 145 'Administrator' @('configuration', 'master data', 'reports and control') $false
Draw-Box $g 70 680 330 145 'Staff Member' @('orders / POS', 'customers', 'inventory operations') $false
Draw-Box $g 1400 150 330 145 'Customer' @('order details', 'invoice / receipt', 'payment record') $false
Draw-Box $g 1400 680 330 145 'Supplier' @('supplier identity', 'purchase item data') $false
Draw-Arrow $g 400 225 665 370 'commands / data'
Draw-Arrow $g 400 750 665 560 'operations'
Draw-Arrow $g 1400 225 1135 370 'sales output'
Draw-Arrow $g 1400 750 1135 560 'purchase data'
Draw-Box $g 700 760 400 120 'MySQL + Public Storage' @('relational business records', 'uploaded images and logo') $false
Draw-Arrow $g 900 600 900 760 'persistent data'
Save-Canvas $c '08-context-diagram'

# 9. DFD level 0
$c = New-Canvas 'Data Flow Diagram - Level 0'
$g = $c.Graphics
Draw-Box $g 50 150 260 125 'Admin / Staff' @('credentials', 'business transactions') $true
Draw-Box $g 50 700 260 125 'Customer / Supplier' @('sales data', 'purchase data') $false
Draw-EllipseNode $g 480 120 360 120 '1. Authentication' $false
Draw-EllipseNode $g 960 120 360 120 '2. Catalogue and Stock' $false
Draw-EllipseNode $g 480 430 360 120 '3. Orders, POS and Billing' $true
Draw-EllipseNode $g 960 430 360 120 '4. Payments and Reports' $true
Draw-Box $g 1460 110 280 130 'D1 Users / Settings' @('accounts, roles', 'shop configuration') $false
Draw-Box $g 1460 320 280 130 'D2 Products / Stock' @('catalogue', 'inventory logs') $false
Draw-Box $g 1460 530 280 130 'D3 Sales Data' @('orders, lines', 'customers, payments') $false
Draw-Box $g 1460 740 280 130 'D4 Supply Data' @('suppliers', 'purchase items') $false
Draw-Arrow $g 310 210 480 180 'login'
Draw-Arrow $g 840 180 1460 175 'read / update'
Draw-Arrow $g 310 260 960 180 'catalogue input'
Draw-Arrow $g 1320 180 1460 385 'product data'
Draw-Arrow $g 310 745 480 490 'order / purchase'
Draw-Arrow $g 840 490 1460 595 'write sales'
Draw-Arrow $g 1320 490 1460 595 'payment / query'
Draw-Arrow $g 1320 530 1460 385 'stock movement'
Draw-Arrow $g 960 550 310 760 'invoice / report'
Draw-Arrow $g 960 520 840 520 'payment status'
Draw-Arrow $g 960 240 660 430 'products / stock'
Save-Canvas $c '09-dfd-level-0'

$script:TitleFont.Dispose()
$script:HeadingFont.Dispose()
$script:BodyFont.Dispose()
$script:SmallFont.Dispose()
$script:Pen.Dispose()
$script:ThinPen.Dispose()
$script:TextBrush.Dispose()
$script:GrayBrush.Dispose()
$script:WhiteBrush.Dispose()
