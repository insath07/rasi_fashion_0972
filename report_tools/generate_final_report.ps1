$ErrorActionPreference = 'Stop'

$ProjectRoot = Split-Path $PSScriptRoot -Parent
$OutputPath = Join-Path $ProjectRoot 'Rasi_Business_Suite_ERP_Final_Project_Report.docx'
$PreviewPath = Join-Path $ProjectRoot 'report_assets\Rasi_Business_Suite_ERP_Final_Project_Report_preview.pdf'
$Screens = Join-Path $ProjectRoot 'report_assets\screenshots'
$Diagrams = Join-Path $ProjectRoot 'report_assets\diagrams'

$wdAlignLeft = 0
$wdAlignCenter = 1
$wdAlignRight = 2
$wdAlignJustify = 3
$wdPageBreak = 7
$wdSectionBreakNextPage = 2
$wdFieldEmpty = -1
$wdCollapseEnd = 0
$wdAutoFitWindow = 2
$wdFormatDocumentDefault = 16
$wdFormatPDF = 17
$wdPageNumberStyleArabic = 0
$wdPageNumberStyleLowercaseRoman = 2
$black = 0
$lightGray = 15132390

$word = $null
$doc = $null

function Set-SelectionStyle([string]$Style, [int]$Alignment = $wdAlignJustify) {
    $script:sel.Style = $Style
    $script:sel.ParagraphFormat.Alignment = $Alignment
    $script:sel.Font.Name = 'Times New Roman'
    $script:sel.Font.Color = $black
    $script:sel.Font.Bold = 0
    $script:sel.Font.Italic = 0
}

function Add-Paragraph([string]$Text, [string]$Style = 'Normal', [int]$Alignment = $wdAlignJustify, [bool]$Bold = $false, [bool]$Italic = $false) {
    Set-SelectionStyle $Style $Alignment
    $script:sel.Font.Bold = if ($Bold) { -1 } else { 0 }
    $script:sel.Font.Italic = if ($Italic) { -1 } else { 0 }
    $script:sel.TypeText($Text)
    $script:sel.TypeParagraph()
}

function Add-BodyBlock([string]$Block) {
    $parts = [regex]::Split($Block.Trim(), "\r?\n\s*\r?\n")
    foreach ($part in $parts) {
        $text = ($part -replace "\r?\n", ' ').Trim()
        if ($text) { Add-Paragraph $text }
    }
}

function Add-Heading([string]$Text, [int]$Level = 1) {
    Add-Paragraph $Text ("Heading " + $Level) $wdAlignLeft
}

function Add-Bullet([string]$Text) {
    Add-Paragraph (([char]0x2022) + ' ' + $Text) 'Normal' $wdAlignJustify
}

function Add-PageBreak {
    $script:sel.InsertBreak($wdPageBreak)
}

function Add-SectionBreak {
    $script:sel.InsertBreak($wdSectionBreakNextPage)
}

function Add-Field([string]$Code) {
    $range = $script:sel.Range
    $field = $script:doc.Fields.Add($range, $wdFieldEmpty, $Code, $true)
    $script:sel.SetRange($field.Result.End, $field.Result.End)
    $script:sel.Collapse($wdCollapseEnd)
    $script:sel.TypeParagraph()
}

function Add-Caption([string]$Label, [string]$Caption) {
    Set-SelectionStyle 'Caption' $wdAlignCenter
    $script:sel.TypeText($Label + ' ')
    $field = $script:doc.Fields.Add($script:sel.Range, $wdFieldEmpty, ('SEQ ' + $Label + ' \* ARABIC'), $true)
    $script:sel.SetRange($field.Result.End, $field.Result.End)
    $script:sel.TypeText(': ' + $Caption)
    $script:sel.TypeParagraph()
}

function Add-Figure([string]$Path, [string]$Caption, [double]$WidthInches = 6.25) {
    if (-not (Test-Path -LiteralPath $Path)) { throw "Figure not found: $Path" }
    Set-SelectionStyle 'Normal' $wdAlignCenter
    $shape = $script:sel.InlineShapes.AddPicture($Path, $false, $true)
    $shape.LockAspectRatio = -1
    $shape.Width = $script:word.InchesToPoints($WidthInches)
    $script:sel.SetRange($shape.Range.End, $shape.Range.End)
    $script:sel.TypeParagraph()
    Add-Caption 'Figure' $Caption
}

function Add-Table([string]$Caption, [string[]]$Headers, [object[]]$Rows, [double]$FontSize = 10) {
    Add-Caption 'Table' $Caption
    $rowCount = $Rows.Count + 1
    $colCount = $Headers.Count
    $table = $script:doc.Tables.Add($script:sel.Range, $rowCount, $colCount)
    $table.Borders.Enable = 1
    $table.AllowAutoFit = $true
    $table.AutoFitBehavior($wdAutoFitWindow)
    $table.Range.Font.Name = 'Times New Roman'
    $table.Range.Font.Size = $FontSize
    $table.Range.Font.Color = $black
    $table.Range.ParagraphFormat.SpaceAfter = 0
    $table.Range.ParagraphFormat.LineSpacingRule = 0
    $table.Rows.Item(1).HeadingFormat = -1
    $table.Rows.Item(1).Range.Font.Bold = -1
    $table.Rows.Item(1).Shading.BackgroundPatternColor = $lightGray
    for ($c = 1; $c -le $colCount; $c++) {
        $table.Cell(1, $c).Range.Text = [string]$Headers[$c - 1]
    }
    for ($r = 0; $r -lt $Rows.Count; $r++) {
        $row = @($Rows[$r])
        for ($c = 0; $c -lt $colCount; $c++) {
            $value = if ($c -lt $row.Count) { [string]$row[$c] } else { '' }
            $table.Cell($r + 2, $c + 1).Range.Text = $value
        }
    }
    $end = $table.Range.End
    $script:sel.SetRange($end, $end)
    $script:sel.TypeParagraph()
}

function Add-CoverMarks {
    $table = $script:doc.Tables.Add($script:sel.Range, 1, 2)
    $table.Borders.Enable = 1
    $table.AllowAutoFit = $true
    $table.AutoFitBehavior($wdAutoFitWindow)
    $table.Cell(1,1).Range.Text = "RF`rRasi Fashion World`rImplemented fallback company mark"
    $table.Cell(1,2).Range.Text = "ERP`rRasi Business Suite`rProject report identifier"
    foreach ($cell in $table.Range.Cells) {
        $cell.Range.Font.Name = 'Times New Roman'
        $cell.Range.Font.Color = $black
        $cell.Range.ParagraphFormat.Alignment = $wdAlignCenter
        $cell.Shading.BackgroundPatternColor = $lightGray
    }
    $table.Cell(1,1).Range.Paragraphs.Item(1).Range.Font.Size = 24
    $table.Cell(1,1).Range.Paragraphs.Item(1).Range.Font.Bold = -1
    $table.Cell(1,2).Range.Paragraphs.Item(1).Range.Font.Size = 24
    $table.Cell(1,2).Range.Paragraphs.Item(1).Range.Font.Bold = -1
    $script:sel.SetRange($table.Range.End, $table.Range.End)
    $script:sel.TypeParagraph()
}

function Add-DatabaseTableSection([string]$Name, [string]$Purpose, [object[]]$Rows, [string]$Relations) {
    Add-Heading $Name 2
    Add-BodyBlock $Purpose
    Add-Table ($Name + ' column definition') @('Column', 'SQL type / constraint', 'Meaning') $Rows 9
    Add-Paragraph ('Relationships and integrity: ' + $Relations)
}

try {
    $word = New-Object -ComObject Word.Application
    $word.Visible = $false
    $word.DisplayAlerts = 0
    $doc = $word.Documents.Add()
    $sel = $word.Selection

    $doc.BuiltInDocumentProperties.Item('Title').Value = 'Rasi Business Suite ERP - Final Project Report'
    $doc.BuiltInDocumentProperties.Item('Subject').Value = 'Software Engineering Final Project Documentation'
    $doc.BuiltInDocumentProperties.Item('Author').Value = 'Student identity not specified in supplied materials'
    $doc.BuiltInDocumentProperties.Item('Company').Value = 'Rasi Fashion World'

    foreach ($section in $doc.Sections) {
        $section.PageSetup.PageWidth = $word.CentimetersToPoints(21)
        $section.PageSetup.PageHeight = $word.CentimetersToPoints(29.7)
        $section.PageSetup.TopMargin = $word.InchesToPoints(1)
        $section.PageSetup.BottomMargin = $word.InchesToPoints(1)
        $section.PageSetup.LeftMargin = $word.InchesToPoints(1)
        $section.PageSetup.RightMargin = $word.InchesToPoints(1)
    }

    $normal = $doc.Styles.Item('Normal')
    $normal.Font.Name = 'Times New Roman'
    $normal.Font.Size = 12
    $normal.Font.Color = $black
    $normal.ParagraphFormat.Alignment = $wdAlignJustify
    $normal.ParagraphFormat.LineSpacingRule = 1
    $normal.ParagraphFormat.SpaceAfter = 6
    $normal.ParagraphFormat.WidowControl = -1

    $h1 = $doc.Styles.Item('Heading 1')
    $h1.Font.Name = 'Times New Roman'
    $h1.Font.Size = 16
    $h1.Font.Bold = -1
    $h1.Font.Color = $black
    $h1.ParagraphFormat.SpaceBefore = 12
    $h1.ParagraphFormat.SpaceAfter = 8
    $h1.ParagraphFormat.KeepWithNext = -1

    $h2 = $doc.Styles.Item('Heading 2')
    $h2.Font.Name = 'Times New Roman'
    $h2.Font.Size = 14
    $h2.Font.Bold = -1
    $h2.Font.Color = $black
    $h2.ParagraphFormat.SpaceBefore = 10
    $h2.ParagraphFormat.SpaceAfter = 6
    $h2.ParagraphFormat.KeepWithNext = -1

    $h3 = $doc.Styles.Item('Heading 3')
    $h3.Font.Name = 'Times New Roman'
    $h3.Font.Size = 12
    $h3.Font.Bold = -1
    $h3.Font.Color = $black
    $h3.ParagraphFormat.SpaceBefore = 8
    $h3.ParagraphFormat.SpaceAfter = 4
    $h3.ParagraphFormat.KeepWithNext = -1

    $captionStyle = $doc.Styles.Item('Caption')
    $captionStyle.Font.Name = 'Times New Roman'
    $captionStyle.Font.Size = 11
    $captionStyle.Font.Italic = -1
    $captionStyle.Font.Color = $black
    $captionStyle.ParagraphFormat.Alignment = $wdAlignCenter
    $captionStyle.ParagraphFormat.SpaceAfter = 8

    foreach ($styleName in @('TOC 1','TOC 2','TOC 3','Hyperlink')) {
        try {
            $style = $doc.Styles.Item($styleName)
            $style.Font.Name = 'Times New Roman'
            $style.Font.Color = $black
            if ($styleName -eq 'Hyperlink') { $style.Font.Underline = 0 }
        } catch { }
    }

    # Cover page
    Add-Paragraph 'UNIVERSITY NAME' 'Normal' $wdAlignCenter $true
    Add-Paragraph 'Not specified in supplied materials' 'Normal' $wdAlignCenter $false $true
    Add-Paragraph 'FACULTY' 'Normal' $wdAlignCenter $true
    Add-Paragraph 'Not specified in supplied materials' 'Normal' $wdAlignCenter $false $true
    Add-Paragraph 'DEPARTMENT' 'Normal' $wdAlignCenter $true
    Add-Paragraph 'Not specified in supplied materials' 'Normal' $wdAlignCenter $false $true
    Add-Paragraph '' 'Normal' $wdAlignCenter
    Add-CoverMarks
    Add-Paragraph 'FINAL PROJECT REPORT' 'Title' $wdAlignCenter $true
    Add-Paragraph 'RASI BUSINESS SUITE ERP' 'Title' $wdAlignCenter $true
    Add-Paragraph 'Business Name: Rasi Fashion World' 'Normal' $wdAlignCenter $true
    Add-Paragraph '' 'Normal' $wdAlignCenter
    $coverRows = @(
        @('Module Name', 'Not specified in supplied materials'),
        @('Module Code', 'Not specified in supplied materials'),
        @('Student Name', 'Not specified in supplied materials'),
        @('Student Registration Number', 'Not specified in supplied materials'),
        @('Lecturer Name', 'Not specified in supplied materials'),
        @('Submission Date', '28 June 2026')
    )
    $coverTable = $doc.Tables.Add($sel.Range, $coverRows.Count, 2)
    $coverTable.Borders.Enable = 0
    $coverTable.AutoFitBehavior($wdAutoFitWindow)
    for ($r=0; $r -lt $coverRows.Count; $r++) {
        $coverTable.Cell($r+1,1).Range.Text = $coverRows[$r][0]
        $coverTable.Cell($r+1,2).Range.Text = $coverRows[$r][1]
        $coverTable.Cell($r+1,1).Range.Font.Bold = -1
    }
    $coverTable.Range.Font.Name = 'Times New Roman'
    $coverTable.Range.Font.Size = 12
    $coverTable.Range.Font.Color = $black
    $sel.SetRange($coverTable.Range.End, $coverTable.Range.End)
    $sel.TypeParagraph()
    Add-Paragraph 'Institutional and personal fields are reported as unavailable because they do not appear in the project files or supplied brief; no identity data has been fabricated.' 'Normal' $wdAlignCenter $false $true

    Add-SectionBreak

    # Front matter
    Add-Heading 'Declaration' 1
    Add-BodyBlock @'
I declare that this report is an original technical account of the Rasi Business Suite ERP implementation supplied for assessment. The descriptions, diagrams, database documentation, screenshots, test results, and limitations were prepared from direct inspection of the workspace and live local system. Where the repository contains no evidence - including the student's identity, institutional affiliation, historical project schedule, and formal user-acceptance sign-off - the report states that limitation instead of assigning unsupported facts.

I further declare that referenced ideas and product comparisons are acknowledged in the References section. The implemented source code and SQL remain the primary evidence for claims about this project.
'@
    Add-Paragraph 'Student signature: Not supplied' 'Normal' $wdAlignLeft
    Add-Paragraph 'Date: 28 June 2026' 'Normal' $wdAlignLeft
    Add-PageBreak

    Add-Heading 'Acknowledgement' 1
    Add-BodyBlock @'
This report acknowledges the open-source communities and official documentation that support the project's technology stack, particularly PHP, Laravel, MySQL, Chart.js, and modern web standards. The project also reflects the operational vocabulary of Rasi Fashion World through its products, customers, orders, stock movements, payments, supplier purchases, invoices, and management reports.

No lecturer, supervisor, university, or external stakeholder name was available in the supplied materials. Consequently, this acknowledgement avoids attributing assistance to individuals whose participation cannot be verified.
'@
    Add-PageBreak

    Add-Heading 'Abstract' 1
    Add-BodyBlock @'
Rasi Business Suite ERP is a focused fashion-retail management application implemented with PHP, Laravel 13.17.0, Blade templates, MySQL, CSS, JavaScript, and Chart.js. It centralizes authentication, dashboards, products, categories, customers, orders, inventory, suppliers, purchase items, payments, reports, settings, invoices, and point-of-sale operations. Its core business rule is transactional stock control: confirmed, packed, and delivered orders reduce stock, purchase entries increase stock, order edits restore previously reduced quantities before recalculation, and every movement is written to an inventory log.

The final implementation contains 49 web routes, 13 controllers, 11 Eloquent models, two service classes, 11 MySQL business tables, approximately 3,758 lines of project PHP, 1,042 lines of production CSS, and 234 lines of shared JavaScript. Admin and staff roles are enforced through Laravel authentication, custom role middleware, and additional controller checks. The interface provides responsive navigation, light and dark themes, KPI cards, charts, searchable tables, printable invoices, thermal receipts, and CSV export.

Verification combined static code review, database inspection, browser captures, route inspection, four automated tests with seven assertions, HTTP role checks, export checks, and local response-time sampling. The inspected automated suite passed. The live pages returned HTTP 200 for normal administrator access, administrator-only pages returned HTTP 403 to staff, CSV and invoice downloads succeeded, and average local HTML response times ranged from 58.3 ms to 178.3 ms over three samples. The review also found open defects: POS search references an absent barcode column and returns HTTP 500, POS tax is calculated in the interface but not persisted in the order total, the dashboard contains a duplicate chart canvas identifier, the configured theme color is not effectively applied, and the imported database lacks Laravel migration tracking. These findings are documented as limitations rather than concealed.
'@
    Add-PageBreak

    Add-Heading 'Table of Contents' 1
    Add-Field 'TOC \o "1-3" \h \z \u'
    Add-PageBreak

    Add-Heading 'List of Figures' 1
    Add-Field 'TOC \h \z \c "Figure"'
    Add-PageBreak

    Add-Heading 'List of Tables' 1
    Add-Field 'TOC \h \z \c "Table"'
    Add-PageBreak

    Add-Heading 'Abbreviations' 1
    Add-Table 'Abbreviations used in this report' @('Abbreviation','Meaning') @(
        @('ACID','Atomicity, Consistency, Isolation, Durability'),
        @('API','Application Programming Interface'),
        @('CRM','Customer Relationship Management'),
        @('CRUD','Create, Read, Update, Delete'),
        @('CSRF','Cross-Site Request Forgery'),
        @('CSS','Cascading Style Sheets'),
        @('DFD','Data Flow Diagram'),
        @('ERP','Enterprise Resource Planning'),
        @('FK','Foreign Key'),
        @('HTML','HyperText Markup Language'),
        @('HTTP','Hypertext Transfer Protocol'),
        @('KPI','Key Performance Indicator'),
        @('MVC','Model-View-Controller'),
        @('ORM','Object-Relational Mapping'),
        @('PDF','Portable Document Format'),
        @('PHP','PHP: Hypertext Preprocessor'),
        @('PK','Primary Key'),
        @('POS','Point of Sale'),
        @('RBAC','Role-Based Access Control'),
        @('SQL','Structured Query Language'),
        @('UAT','User Acceptance Testing'),
        @('UI','User Interface'),
        @('XSS','Cross-Site Scripting')
    ) 10

    Add-SectionBreak

    # Chapter 1
    Add-Heading 'Chapter 1 - Introduction' 1
    Add-Heading '1.1 Background' 2
    Add-BodyBlock @'
Fashion retail joins catalogue management, customer interaction, sales processing, payment collection, and fast-moving stock. When these activities are recorded in disconnected forms or spreadsheets, the business has to reconcile quantities and totals repeatedly. An ERP-style application provides a shared data model and a controlled workflow so that the product sold at the order desk is the same product represented in stock, the invoice, the customer history, and management reports.

Rasi Business Suite ERP implements this integration for Rasi Fashion World. It is a browser-based, self-hosted Laravel application rather than a full general-ledger or manufacturing ERP. Its scope is deliberately operational: products, categories, customers, orders, POS, stock, suppliers, purchase items, payments, reports, invoices, and business settings. The database and source code were created on 28 June 2026 and are configured for a MySQL database named erp_0972.
'@
    Add-Heading '1.2 Problem Statement' 2
    Add-BodyBlock @'
The repository does not contain an approved proposal, interviews, legacy-system screenshots, or a measured as-is process study. Therefore, this report does not assert unverified facts about a former manual system. The problem addressed by the implementation can instead be stated directly from the code: Rasi Fashion World requires one controlled application in which users can maintain fashion items and customers, process orders and counter sales, change stock with an audit trail, record payments and supplier purchases, produce invoices or receipts, and obtain summarized operational reports.

Without these linked functions, stock reduction, payment status, order totals, and customer history can diverge. The implemented services specifically address that consistency risk through database transactions, calculated order totals, stock-reduction flags, inventory movement records, and payment-status synchronization.
'@
    Add-Heading '1.3 Objectives' 2
    Add-Bullet 'Provide authenticated access for active administrator and staff accounts.'
    Add-Bullet 'Maintain a searchable catalogue of categorized fashion products, prices, attributes, images, status, and stock.'
    Add-Bullet 'Maintain customers and expose their order and payment histories.'
    Add-Bullet 'Process multi-line orders and POS sales with calculated totals, discounts, delivery charges, and payment states.'
    Add-Bullet 'Keep stock consistent through sales reductions, purchase increases, manual adjustments, returns during order edits, and movement logs.'
    Add-Bullet 'Provide management visibility through dashboard KPIs, charts, filtered reports, printing, and CSV export.'
    Add-Bullet 'Produce printable invoices and receipt-oriented POS output.'
    Add-Bullet 'Separate administrator-only configuration and master-data functions from shared operational tasks.'

    Add-Heading '1.4 Scope' 2
    Add-Table 'Implemented scope and explicit boundaries' @('Area','Implemented','Boundary / not implemented') @(
        @('Identity and access','Login, logout, public staff registration, admin/staff checks, active/inactive status','No MFA, password reset, email verification, permission editor, or role-management screen'),
        @('Sales','Orders, POS, invoice HTML, thermal receipt, discounts, delivery charge, payment method/status','No returns screen, tax persistence, quotation workflow, ecommerce integration, or PDF engine'),
        @('Inventory','Current quantity, low/out-of-stock classification, movement logs, purchases, manual adjustments','No barcode field, lot/serial tracking, warehouse/branch locations, reorder automation, or stocktake approval'),
        @('CRM','Customer contact records, order history, payment history','No campaigns, communication log, loyalty program, or customer portal'),
        @('Reporting','Daily/weekly/monthly sales, product, customer, stock, low-stock, order and payment reports; CSV and print','No scheduled distribution, saved reports, forecasting, BI cube, or drill-through analytics'),
        @('Configuration','Shop identity, contact details, currency, stock threshold, logo, invoice footer, theme-color value','No tax configuration, branch configuration, backup UI, or effective application of the stored theme accent')
    ) 9

    Add-Heading '1.5 Project Benefits' 2
    Add-BodyBlock @'
The system's principal benefit is traceability. A sale links an order to a customer and user, each order line to a product, stock movements to their order or purchase reference, and payments back to both the order and customer. Managers receive immediate indicators for sales, orders, customers, and stock, while staff use the same product and customer records during daily operations.

The focused design is also locally deployable and understandable. Laravel conventions separate routes, controllers, services, models, and views; the SQL is portable to MySQL or MariaDB; and the interface can run through Apache/XAMPP or the Laravel development server. The result is an appropriate foundation for a small fashion retailer, provided that the documented production-hardening and POS defects are addressed before live financial use.
'@
    Add-Table 'Verified project evidence baseline' @('Evidence','Verified result') @(
        @('Framework runtime','Laravel 13.17.0 on PHP 8.5.5; composer requires PHP 8.3 or later'),
        @('Application structure','49 routes, 13 controllers, 11 models, 2 services, 24 Blade view files'),
        @('Data model','11 InnoDB tables in erp_0972; live database contains 26 rows across those tables'),
        @('Code volume','Approximately 3,758 project PHP lines, 1,042 production CSS lines, and 234 shared JavaScript lines'),
        @('Automated test result','4 tests passed, 7 assertions, 2.506 seconds'),
        @('Browser evidence','15 verified captures from the isolated Rasi runtime and phpMyAdmin'),
        @('SQL artifact','erp_0972.sql, 20,881 bytes, SHA-256 63A49E9C7DB52DD82A79649D6C1A864BD7FA3260086F3E6174446654F42621B5')
    ) 9

    # Chapter 2
    Add-PageBreak
    Add-Heading 'Chapter 2 - Literature Review' 1
    Add-Heading '2.1 Enterprise Resource Planning' 2
    Add-BodyBlock @'
ERP systems integrate related business processes and data into a common information environment. The important concept is not simply the number of modules; it is the controlled sharing of transactions across functions. Microsoft describes ERP as connecting and automating core processes such as finance, procurement, manufacturing, and supply chain [1]. Academic literature similarly emphasizes integration, process standardization, and enterprise-wide information visibility [12-14].

Rasi Business Suite applies this principle at a smaller scale. Its sales, catalogue, customer, inventory, purchase, payment, invoice, and reporting features use one relational schema. It does not claim the accounting, manufacturing, global compliance, or extensibility breadth of commercial ERP platforms. It is best classified as a focused retail operations ERP.
'@
    Add-Heading '2.2 Inventory Systems' 2
    Add-BodyBlock @'
An inventory system must represent both the current balance and the reason for change. A balance alone cannot explain whether stock was sold, purchased, returned, or manually corrected. The implementation therefore stores stock_quantity on products for fast operational reads and writes a separate inventory_logs record containing movement type, signed quantity change, resulting balance, optional reference, note, user, and timestamp.

The MySQL InnoDB engine is appropriate for this work because it supports ACID transactions, row-level locking, primary-key organization, and foreign-key constraints [6]. Rasi uses transactions when creating or updating orders and when adding or reversing purchase items, limiting the risk that a document is saved without its related stock movement.
'@
    Add-Heading '2.3 Order Management' 2
    Add-BodyBlock @'
Order management coordinates customer identity, order date, line items, pricing, status, payment information, and fulfillment. In this project, pending orders do not reduce stock. Confirmed, packed, and delivered orders do. The stock_reduced flag prevents repeated reduction, while an edit restores prior lines before replacing them and evaluating the new order state. This is a practical implementation of state-dependent inventory control.

The separate POS interface reuses OrderService rather than creating a second sales ledger. That reuse is architecturally sound, but the current tax calculation is not represented in the shared order payload, producing a known discrepancy discussed in Chapters 9 and 13.
'@
    Add-Heading '2.4 Customer Management' 2
    Add-BodyBlock @'
Operational customer management requires reliable contact data and transactional context. The Customer model owns orders and payments, and the customer-history view presents both collections together. This provides a modest CRM capability suitable for service and follow-up, although it does not implement marketing automation, segmentation, consent management, or communication records.
'@
    Add-Heading '2.5 PHP, Laravel, MySQL, JavaScript and CSS' 2
    Add-BodyBlock @'
PHP is an open-source server-side language suited to web development and capable of generating HTML, processing forms, managing cookies, and connecting to databases [4]. Laravel adds routing, request validation, middleware, authentication integration, Blade templating, Eloquent ORM, database transactions, storage abstraction, testing support, and conventions that organize PHP into maintainable layers. Laravel's validation documentation confirms the request-oriented rules and automatic error redirection used throughout this project [2].

MySQL supplies relational persistence with InnoDB foreign keys and transactions [6-7]. Client-side JavaScript implements theme switching, responsive interactions, order-line calculation, POS cart behavior, alerts, table filtering, and Chart.js initialization. CSS variables, grid layouts, media queries, and print rules create the visual system. Chart.js is configured with responsive canvases and maintainAspectRatio disabled inside dedicated containers, consistent with its documented responsive model [8].
'@
    Add-Heading '2.6 Enterprise Applications and Product Comparison' 2
    Add-BodyBlock @'
Commercial enterprise products provide a useful benchmark, but they target wider organizational needs. SAP Business One covers accounting, financials, purchasing, inventory, sales, CRM, reporting, and analytics for smaller businesses [9]. NetSuite is positioned as a cloud ERP suite with financial and broader enterprise functions [10]. Dynamics 365 Business Central connects finance, sales, service, operations, Microsoft 365, workflow, analytics, and extension ecosystems [1]. Odoo Inventory is both an inventory and warehouse-management application within a modular suite [3]. Zoho Inventory emphasizes real-time stock, serial and batch tracking, warehouse transfer, shipping integrations, accounting integration, and analytics [11].
'@
    Add-Table 'Comparison with selected ERP and inventory platforms' @('System','Primary breadth','Deployment / ecosystem','Comparison with Rasi implementation') @(
        @('Rasi Business Suite ERP','Fashion catalogue, customers, sales, POS, stock, purchases, payments, reports, settings','Self-hosted Laravel/MySQL application with direct source access','Narrower but tailored and transparent; lacks accounting, warehouse, integration, and compliance breadth'),
        @('SAP Business One','Finance, purchasing, inventory, sales, CRM, reporting and analytics','Commercial SMB ERP with SAP ecosystem and deployment services','Much broader controls and finance; Rasi is lighter and locally customizable'),
        @('Oracle NetSuite','Cloud ERP and financial management with enterprise suite coverage','Commercial cloud platform and partner ecosystem','NetSuite provides cloud-scale finance and integration; Rasi focuses on store operations'),
        @('Microsoft Dynamics 365 Business Central','Finance, sales, service, supply chain, workflows, analytics and AI','Microsoft cloud, Microsoft 365, Power Platform and marketplace integrations','Business Central offers wider process depth; Rasi is simpler to inspect and deploy locally'),
        @('Odoo Enterprise','Modular business suite with inventory and warehouse management','Commercial/open modular ecosystem with add-on applications','Odoo supports richer warehouse and reordering workflows; Rasi has direct stock and audit movement logic'),
        @('Zoho Inventory','Inventory, orders, warehouses, serial/batch tracking, shipping and analytics','Cloud product integrated with Zoho applications and carriers','Zoho has stronger logistics integration; Rasi includes local POS and project-specific control')
    ) 8.5

    # Chapter 3
    Add-PageBreak
    Add-Heading 'Chapter 3 - System Analysis' 1
    Add-Heading '3.1 Existing System' 2
    Add-BodyBlock @'
No legacy application, paper form, spreadsheet, interview transcript, or signed requirements specification is present in the workspace. The existing-system analysis is therefore bounded by the implemented solution. The source indicates a need to consolidate fashion-product data, customer contacts, orders, counter sales, stock changes, supplier purchases, payments, and reporting. It would be inaccurate to quantify legacy delays, error rates, or costs without external evidence.
'@
    Add-Heading '3.2 Problems Addressed' 2
    Add-Bullet 'Disconnected product, customer, sales, and stock records are replaced by foreign-key-linked data.'
    Add-Bullet 'Stock changes are made explainable through movement type, signed quantity, resulting balance, reference, note, user, and timestamp.'
    Add-Bullet 'Order totals are calculated from line items rather than accepted as an arbitrary header value.'
    Add-Bullet 'Order status determines when stock is reserved through actual reduction.'
    Add-Bullet 'Payment entries synchronize the order payment state as unpaid, partially paid, or paid.'
    Add-Bullet 'Role gates prevent staff from accessing configuration, reporting, supplier, purchase, payment, and category administration.'
    Add-Bullet 'Dashboards and reports turn operational rows into summaries and charts.'

    Add-Heading '3.3 Functional Requirements' 2
    Add-Table 'Functional requirements traceability' @('ID','Requirement','Implementation evidence','Status') @(
        @('FR-01','Authenticate active users and terminate sessions securely','AuthController; auth middleware; session regeneration/invalidation','Implemented'),
        @('FR-02','Separate administrator and staff access','EnsureRole middleware, route groups, controller checks, sidebar conditions','Implemented with two fixed roles'),
        @('FR-03','Manage categories and products','CategoryController, ProductController, validation, storage uploads','Implemented; category admin-only, product writes admin-only'),
        @('FR-04','Manage customers and histories','CustomerController, customer detail view, order/payment relationships','Implemented'),
        @('FR-05','Create and edit multi-line orders','OrderController and OrderService transactions','Implemented'),
        @('FR-06','Reduce and restore stock by order state','OrderService plus InventoryService and stock_reduced flag','Implemented'),
        @('FR-07','Perform POS checkout and print receipt','PosController, client cart, shared OrderService, receipt view','Partially implemented; barcode and tax defects open'),
        @('FR-08','Adjust stock and inspect movement history','InventoryController and inventory_logs','Implemented'),
        @('FR-09','Manage suppliers and purchases','SupplierController and PurchaseItemController','Implemented; purchases affect stock'),
        @('FR-10','Record payments and synchronize order status','PaymentController and OrderService.syncPaymentStatus','Implemented'),
        @('FR-11','Display dashboard analytics','DashboardController and Chart.js views','Implemented; one duplicate chart identifier'),
        @('FR-12','Generate reports, CSV, invoices and receipts','ReportController, invoice and receipt views','Implemented as HTML/CSV, not PDF'),
        @('FR-13','Configure shop identity and operational defaults','SettingController and settings table','Implemented; theme accent is not effectively consumed')
    ) 8.5

    Add-Heading '3.4 Non-functional Requirements' 2
    Add-Table 'Non-functional requirements and observed evidence' @('Quality','Expected characteristic','Observed implementation') @(
        @('Security','Authenticated, authorized, validated access','CSRF middleware, hashed passwords, auth/role middleware, escaped Blade output; production gaps documented'),
        @('Reliability','Consistent multi-table business transactions','DB transactions for order and purchase workflows; foreign keys; negative-stock guard'),
        @('Usability','Clear, responsive operational interface','Sidebar, forms, tables, search, badges, cards, responsive breakpoints, dark/light modes'),
        @('Performance','Responsive local use and efficient relational queries','Local HTML averages 58.3-178.3 ms; pagination/eager loading used; growth risks remain'),
        @('Maintainability','Separation of UI, business rules and data access','Laravel routes/controllers/services/models/views; shared support helper'),
        @('Portability','Common local-server stack','PHP 8.3+, MySQL/MariaDB, Apache/XAMPP or artisan server'),
        @('Auditability','Explain consequential stock changes','inventory_logs with references and timestamps; no general audit log for other entities'),
        @('Availability','Suitable for local browser operation','No cloud redundancy, offline synchronization, SLA, or monitoring implementation')
    ) 9

    Add-Heading '3.5 Feasibility Study' 2
    Add-Heading '3.5.1 Technical Feasibility' 3
    Add-BodyBlock @'
The solution uses mature, compatible technologies and ran successfully in the supplied Windows workspace. Dependencies are locked by Composer, the storage link exists, MySQL is accessible, all expected business tables are present, and browser pages render. The main technical work before production is defect correction, environment hardening, broader tests, and migration-state normalization rather than a change of platform.
'@
    Add-Heading '3.5.2 Operational Feasibility' 3
    Add-BodyBlock @'
The two-role interface maps to a small retailer: staff handle shared operational pages, while administrators control master data, suppliers, purchases, payments, reports, and settings. The exposed public staff-registration route and unrestricted staff stock adjustments require a business policy decision before deployment. Formal user acceptance has not been evidenced.
'@
    Add-Heading '3.5.3 Economic Feasibility' 3
    Add-BodyBlock @'
The code relies primarily on open-source runtime components and can operate on an existing PHP/MySQL environment. No license, hosting, development-hour, training, or maintenance-cost records were supplied, so this report does not present an unsupported return-on-investment calculation. Economic feasibility is plausible for a small local deployment but must be assessed with actual infrastructure and support costs.
'@
    Add-Heading '3.5.4 Schedule Feasibility' 3
    Add-BodyBlock @'
No dated project plan or version-control history is available. Appendix K provides a clearly labelled, non-historical work-package timeline that can be used to reproduce or extend the solution; it is not represented as the original schedule.
'@

    # Chapter 4
    Add-PageBreak
    Add-Heading 'Chapter 4 - System Design' 1
    Add-Heading '4.1 Overall Architecture' 2
    Add-BodyBlock @'
The application follows Laravel's web MVC conventions with an explicit service layer for the most consequential business operations. Blade renders server-side HTML; custom CSS and JavaScript provide presentation and interaction; route middleware authenticates and authorizes requests; controllers validate and coordinate use cases; services execute transactional order and inventory rules; Eloquent models map relational records; and MySQL stores operational data. Uploaded product images and shop logos use Laravel's public disk.
'@
    Add-Figure (Join-Path $Diagrams '01-system-architecture.png') 'Implemented system architecture and deployment boundary.'

    Add-Heading '4.2 ERP and Business Workflow' 2
    Add-BodyBlock @'
The central stock loop begins with an administrator recording a supplier purchase, which increases product stock and records a movement. Products become available to orders and POS. A qualifying order status decreases stock and generates another movement. Payments, invoices, receipts, customer histories, dashboard measures, and reports consume the resulting transaction data.
'@
    Add-Figure (Join-Path $Diagrams '07-business-workflow.png') 'End-to-end purchasing, inventory, sales, payment, and reporting workflow.'

    Add-Heading '4.3 Use Case Design' 2
    Add-BodyBlock @'
Both active roles authenticate, view the dashboard and product catalogue, manage customers and orders, operate POS, adjust stock, and use light/dark themes. Administrators additionally control categories, product writes, suppliers, purchase items, payments, reports, settings, and destructive customer operations. The application does not provide a permission editor; these capabilities are coded in route groups and controller conditions.
'@
    Add-Figure (Join-Path $Diagrams '03-use-case-diagram.png') 'Use cases available to administrator and staff roles.'

    Add-Heading '4.4 Activity Design' 2
    Add-Figure (Join-Path $Diagrams '04-activity-diagram.png') 'Order and POS activity through validation, transaction, stock control, and output.'

    Add-Heading '4.5 Context Diagram' 2
    Add-Figure (Join-Path $Diagrams '08-context-diagram.png') 'System context showing users, business parties, and persistent storage.'

    Add-Heading '4.6 Data Flow Diagram' 2
    Add-Figure (Join-Path $Diagrams '09-dfd-level-0.png') 'Level-0 data flow between actors, processes, and data stores.'

    Add-Heading '4.7 Entity-Relationship Design' 2
    Add-Figure (Join-Path $Diagrams '02-er-diagram.png') 'Entity-relationship overview of all 11 implemented tables.'

    Add-Heading '4.8 Navigation Structure' 2
    Add-Figure (Join-Path $Diagrams '05-navigation-flow.png') 'Role-sensitive navigation and printable output flow.'

    Add-Heading '4.9 Database Relationship and Integrity Design' 2
    Add-Figure (Join-Path $Diagrams '06-database-relationships.png') 'Database relationships, referential behavior, and stock-integrity paths.'

    Add-Table 'Key business rules encoded in the design' @('Rule','Implemented behavior','Location') @(
        @('Active login','Authentication requires matching credentials and status=active','AuthController.login'),
        @('Stock status','Out at <=0, low at 1..configured limit, otherwise in stock','Erp.stockText'),
        @('Sale stock timing','Confirmed, Packed and Delivered reduce stock; Pending and Cancelled do not','OrderService.STOCK_STATUSES'),
        @('Order edit','Previously reduced stock is restored before lines are replaced and reevaluated','OrderService.update / restoreStock'),
        @('No negative stock','Any adjustment producing a negative result raises validation error','InventoryService.adjust'),
        @('Purchase effect','Saving a purchase increases stock; deleting it attempts reversal','PurchaseItemController'),
        @('Payment synchronization','Sum of payments determines Unpaid, Partially Paid or Paid','OrderService.syncPaymentStatus'),
        @('Deletion safety','Categories, customers, products and suppliers with dependent history are guarded','Controllers plus foreign keys')
    ) 8.5

    # Chapter 5
    Add-PageBreak
    Add-Heading 'Chapter 5 - Database Design' 1
    Add-BodyBlock @'
The MySQL database erp_0972 contains 11 InnoDB business tables with utf8mb4 text storage, integer surrogate primary keys, timestamps, explicit enum states, decimal monetary values, indexed search/status columns, and foreign-key actions selected according to business meaning. The migration and SQL dump describe the same business schema. The imported live database has no migrations table, so artisan migrate:status reports "Migration table not found" even though all business tables exist.
'@
    Add-Figure (Join-Path $Screens '15-database.png') 'Live phpMyAdmin structure view of the erp_0972 database and its 11 tables.'

    Add-DatabaseTableSection '5.1 users' @'
The users table stores authenticated identities and the fixed role/status attributes used by middleware. Passwords are hashed and hidden by the Eloquent model when serialized.
'@ @(
        @('id','BIGINT UNSIGNED, PK, auto increment','User identifier'),
        @('name','VARCHAR(255), required','Displayed user name'),
        @('email','VARCHAR(255), required, unique','Login identifier'),
        @('email_verified_at','TIMESTAMP, nullable','Scaffold-compatible verification timestamp; not used by routes'),
        @('password','VARCHAR(255), required','One-way password hash'),
        @('role','ENUM(admin, staff), indexed, default staff','Authorization role'),
        @('status','ENUM(active, inactive), indexed, default active','Login and middleware eligibility'),
        @('remember_token','VARCHAR(100), nullable','Remember-me token'),
        @('created_at / updated_at','TIMESTAMP, nullable','Record timestamps')
    ) 'orders.created_by, purchase_items.created_by, payments.created_by, and inventory_logs.created_by reference users.id with SET NULL on user deletion.'

    Add-DatabaseTableSection '5.2 categories' @'
Categories organize fashion products and provide an active/inactive master-data state. Category deletion is blocked by the controller when products exist even though the product foreign key also supports SET NULL.
'@ @(
        @('id','BIGINT UNSIGNED, PK, auto increment','Category identifier'),
        @('category_name','VARCHAR(255), indexed, required','Category display name; controller enforces uniqueness'),
        @('description','TEXT, nullable','Category explanation'),
        @('status','ENUM(Active, Inactive), indexed','Availability state'),
        @('created_at / updated_at','TIMESTAMP, nullable','Record timestamps')
    ) 'One category has many products. products.category_id becomes NULL if a category is deleted at database level.'

    Add-DatabaseTableSection '5.3 products' @'
Products are the central catalogue and stock-balance entity. The table stores descriptive fashion attributes, selling price, current quantity, optional image path, and lifecycle status. A barcode is not present, despite the POS controller attempting to query one.
'@ @(
        @('id','BIGINT UNSIGNED, PK, auto increment','Product identifier'),
        @('product_name','VARCHAR(255), indexed, required','Catalogue name'),
        @('category_id','BIGINT UNSIGNED, nullable, FK','Category membership'),
        @('brand / size / color','VARCHAR, nullable','Fashion attributes'),
        @('price','DECIMAL(12,2), default 0','Current selling price'),
        @('stock_quantity','INT, indexed, default 0','Current stock balance'),
        @('image','VARCHAR(255), nullable','Relative public-disk image path'),
        @('description','TEXT, nullable','Product details'),
        @('status','ENUM(Active, Inactive), indexed','Catalogue availability'),
        @('created_at / updated_at','TIMESTAMP, nullable','Record timestamps')
    ) 'Belongs to category; has order_items and inventory_logs; purchase_items references products with RESTRICT; order_items also restrict product deletion.'

    Add-DatabaseTableSection '5.4 customers' @'
Customers store contact and location data used by orders, invoices, payment records, and history views. POS creates or reuses a Walk-in Customer record when no customer is selected.
'@ @(
        @('id','BIGINT UNSIGNED, PK, auto increment','Customer identifier'),
        @('customer_name','VARCHAR(255), indexed, required','Display and invoice name'),
        @('phone','VARCHAR(40), nullable, indexed','Contact number'),
        @('email','VARCHAR(255), nullable, indexed','Contact email; controller enforces uniqueness when present'),
        @('address','TEXT, nullable','Billing/contact address'),
        @('city','VARCHAR(255), nullable, indexed','Searchable city'),
        @('created_at / updated_at','TIMESTAMP, nullable','Record timestamps')
    ) 'One customer has many orders and payments. Order references restrict deletion; payment customer references become NULL on deletion.'

    Add-DatabaseTableSection '5.5 orders' @'
Orders store document-level totals, workflow states, payment metadata, creator, and a stock_reduced control flag. OrderService calculates total_amount and grand_total from validated line items rather than trusting a submitted header total.
'@ @(
        @('id','BIGINT UNSIGNED, PK, auto increment','Order / invoice identifier'),
        @('customer_id','BIGINT UNSIGNED, FK, required','Owning customer'),
        @('order_date','DATE, indexed, required','Business date'),
        @('total_amount','DECIMAL(12,2), default 0','Sum of line subtotals'),
        @('discount','DECIMAL(12,2), default 0','Order discount'),
        @('delivery_charge','DECIMAL(12,2), default 0','Delivery amount'),
        @('grand_total','DECIMAL(12,2), default 0','max(0, total-discount+delivery)'),
        @('order_status','ENUM(Pending, Confirmed, Packed, Delivered, Cancelled), indexed','Fulfillment state'),
        @('payment_status','ENUM(Unpaid, Paid, Partially Paid), indexed','Payment state'),
        @('payment_method','ENUM(Cash, Bank Transfer, Card, Online Payment), nullable','Selected method'),
        @('notes','TEXT, nullable','Operational note'),
        @('created_by','BIGINT UNSIGNED, nullable, FK','Creating user'),
        @('stock_reduced','BOOLEAN, indexed, default false','Prevents repeated sale reduction'),
        @('created_at / updated_at','TIMESTAMP, nullable','Record timestamps')
    ) 'Belongs to customer and optional creator; has many order_items and payments. Items and payments cascade when an order is deleted at database level, although no order-delete route exists.'

    Add-DatabaseTableSection '5.6 order_items' @'
Order items preserve the product, quantity, captured unit price, and calculated subtotal for each order line. Capturing price protects historical documents from later catalogue price changes.
'@ @(
        @('id','BIGINT UNSIGNED, PK, auto increment','Line identifier'),
        @('order_id','BIGINT UNSIGNED, FK, required','Parent order'),
        @('product_id','BIGINT UNSIGNED, FK, required','Sold product'),
        @('quantity','INT UNSIGNED, required','Units sold'),
        @('price','DECIMAL(12,2), required','Captured unit price'),
        @('subtotal','DECIMAL(12,2), required','price multiplied by quantity'),
        @('created_at / updated_at','TIMESTAMP, nullable','Record timestamps')
    ) 'Belongs to one order and one product. Order deletion cascades; product deletion is restricted.'

    Add-DatabaseTableSection '5.7 suppliers' @'
Suppliers contain contact, company, product-type, and status information for sourcing fashion inventory.
'@ @(
        @('id','BIGINT UNSIGNED, PK, auto increment','Supplier identifier'),
        @('supplier_name','VARCHAR(255), indexed, required','Supplier contact/display name'),
        @('phone','VARCHAR(40), nullable','Telephone'),
        @('email','VARCHAR(255), nullable','Email address'),
        @('address','TEXT, nullable','Postal/business address'),
        @('company_name','VARCHAR(255), nullable','Company identity'),
        @('product_type','VARCHAR(255), nullable, indexed','Supplied category/type'),
        @('status','ENUM(Active, Inactive), indexed','Availability state'),
        @('created_at / updated_at','TIMESTAMP, nullable','Record timestamps')
    ) 'One supplier has many purchase_items. Supplier deletion is restricted when purchases exist and is also guarded in the controller.'

    Add-DatabaseTableSection '5.8 purchase_items' @'
Purchase items represent supplier stock receipts rather than full purchase-order headers. Saving an item increases product stock; deleting it reverses the quantity inside a transaction.
'@ @(
        @('id','BIGINT UNSIGNED, PK, auto increment','Purchase-entry identifier'),
        @('supplier_id','BIGINT UNSIGNED, FK, required','Source supplier'),
        @('product_id','BIGINT UNSIGNED, FK, required','Received product'),
        @('purchase_quantity','INT UNSIGNED, required','Units received'),
        @('purchase_cost','DECIMAL(12,2), required','Recorded purchase cost value'),
        @('purchase_date','DATE, indexed, required','Receipt date'),
        @('note','TEXT, nullable','Operational note'),
        @('created_by','BIGINT UNSIGNED, nullable, FK','Recording user'),
        @('created_at / updated_at','TIMESTAMP, nullable','Record timestamps')
    ) 'Belongs to supplier and product with RESTRICT deletion; creator becomes NULL if the user is removed.'

    Add-DatabaseTableSection '5.9 payments' @'
Payments record money received against orders and customers. After insertion or deletion, the application sums related amounts and updates the order payment status.
'@ @(
        @('id','BIGINT UNSIGNED, PK, auto increment','Payment identifier'),
        @('order_id','BIGINT UNSIGNED, nullable, FK','Related order'),
        @('customer_id','BIGINT UNSIGNED, nullable, FK','Related customer'),
        @('payment_date','DATE, indexed, required','Payment date'),
        @('payment_method','ENUM(Cash, Bank Transfer, Card, Online Payment)','Collection method'),
        @('amount','DECIMAL(12,2), required','Amount received'),
        @('payment_status','ENUM(Paid, Partially Paid), default Paid','Entry status'),
        @('note','TEXT, nullable','Payment note'),
        @('created_by','BIGINT UNSIGNED, nullable, FK','Recording user'),
        @('created_at / updated_at','TIMESTAMP, nullable','Record timestamps')
    ) 'Order deletion cascades payments; customer and creator references become NULL on parent deletion.'

    Add-DatabaseTableSection '5.10 inventory_logs' @'
Inventory logs form the stock audit trail. Each record captures the movement category, signed quantity delta, post-movement balance, optional source reference, note, and creator.
'@ @(
        @('id','BIGINT UNSIGNED, PK, auto increment','Movement identifier'),
        @('product_id','BIGINT UNSIGNED, FK, required','Affected product'),
        @('movement_type','ENUM(sale, purchase, adjustment, return), indexed','Reason category'),
        @('quantity_change','INT, required','Signed stock delta'),
        @('stock_after','INT, required','Balance after change'),
        @('reference_type','VARCHAR(255), nullable, indexed','Logical source type: order, purchase, manual'),
        @('reference_id','BIGINT UNSIGNED, nullable, indexed','Logical source identifier'),
        @('note','TEXT, nullable','Human-readable reason'),
        @('created_by','BIGINT UNSIGNED, nullable, FK','Responsible user'),
        @('created_at / updated_at','TIMESTAMP, nullable','Movement timestamp')
    ) 'Belongs to product with CASCADE on product deletion and optional creator with SET NULL. reference_type/reference_id is a logical pair without a foreign-key constraint.'

    Add-DatabaseTableSection '5.11 settings' @'
Settings store the single shop profile used by the interface, invoices, money formatting, stock threshold, uploads, and branding controls. The application reads or creates the first row; the database does not enforce a single-record constraint.
'@ @(
        @('id','BIGINT UNSIGNED, PK, auto increment','Settings identifier'),
        @('shop_name','VARCHAR(255), default Rasi Fashion World','Business display name'),
        @('shop_logo','VARCHAR(255), nullable','Public-disk logo path'),
        @('shop_address','TEXT, nullable','Invoice/business address'),
        @('shop_phone','VARCHAR(40), nullable','Contact number'),
        @('shop_email','VARCHAR(255), nullable','Contact email'),
        @('currency','VARCHAR(10), default LKR','Money prefix'),
        @('low_stock_alert_limit','INT UNSIGNED, default 5','Low-stock threshold'),
        @('invoice_footer_message','TEXT, nullable','Printed invoice footer'),
        @('theme_color','VARCHAR(30), default #d9468f','Stored accent selection'),
        @('created_at / updated_at','TIMESTAMP, nullable','Record timestamps')
    ) 'No foreign keys. Erp.settings returns the first row or creates defaults; repeated calls are not cached.'

    # Chapter 6
    Add-PageBreak
    Add-Heading 'Chapter 6 - System Development' 1
    Add-Heading '6.1 Development Methodology' 2
    Add-BodyBlock @'
The workspace has no Git repository, sprint backlog, issue history, requirements baseline, or dated design log. A historical methodology therefore cannot be verified. The code organization demonstrates modular and incremental construction - authentication, master data, transactions, stock services, reports, and presentation are separable - but this is an architectural observation rather than proof that Scrum, Waterfall, or another named method was formally followed.

For future continuation, an iterative method is recommended: stabilize schema and automated tests first; correct POS and theme defects; harden security; validate each module with users; then add integrations. This sequence preserves the working core while reducing financial and inventory risk.
'@
    Add-Heading '6.2 Folder Structure' 2
    Add-Table 'Implemented project folder structure' @('Path','Responsibility','Examples') @(
        @('app/Http/Controllers','Request validation and use-case coordination','AuthController, OrderController, ReportController'),
        @('app/Http/Middleware','Authorization gate','EnsureRole'),
        @('app/Models','Eloquent entities and relationships','Product, Order, Payment, User'),
        @('app/Services','Transactional business rules','OrderService, InventoryService'),
        @('app/Support','Shared formatting and default settings','Erp helper'),
        @('database/migrations','Programmatic schema creation','create_rasi_erp_tables migration'),
        @('database/seeders','Default accounts and sample business records','DatabaseSeeder'),
        @('resources/views','Blade user interfaces and print views','dashboard, modules, invoice, receipt'),
        @('public/assets','Directly served production CSS, JS, and placeholder image','rasi.css, rasi.js'),
        @('routes','Web route definitions','web.php'),
        @('tests','PHPUnit unit and feature tests','ExampleTest, PosTest'),
        @('storage','Logs, sessions, cached views, uploaded public files','Laravel runtime storage'),
        @('vendor','Composer-installed framework dependencies','Laravel and PHPUnit packages')
    ) 9

    Add-Heading '6.3 Project Architecture' 2
    Add-BodyBlock @'
Routes declare guest, shared authenticated, and administrator-only boundaries. Controllers validate input and prepare views. Eloquent models define fillable attributes, casts, and relationships. OrderService and InventoryService concentrate cross-entity rules so that standard orders and POS share stock behavior. Blade templates render server-side data; a single application layout owns navigation, alerts, charts, and shared assets.
'@
    Add-Heading '6.4 Frontend Implementation' 2
    Add-BodyBlock @'
The live UI uses resources/views with public/assets/css/rasi.css and public/assets/js/rasi.js loaded directly. Vite and Tailwind scaffolding exist in package.json, resources/css/app.css, and vite.config.js, but the Blade layouts do not call the @vite directive. Consequently, the implemented interface does not depend on a Vite build for normal operation.

The CSS uses grid and flex layouts, reusable cards, badges, fields, buttons, responsive data tables, product cards, chart containers, invoice formatting, and an 80 mm receipt layout. Breakpoints at 1120 px and 860 px collapse grids, move the sidebar off-canvas, reduce chart heights, and simplify POS/order layouts. JavaScript handles theme persistence, the mobile sidebar, SweetAlert notifications, confirmation dialogs, visible-row filtering, Chart.js instances, and dynamic order lines. POS has a page-specific cart implementation.
'@
    Add-Heading '6.5 Backend and Database Implementation' 2
    Add-BodyBlock @'
Laravel 13.17.0 runs on PHP 8.5.5 in the inspected environment, while composer.json declares PHP ^8.3. Controllers use request validation and route-model binding. Eloquent supplies relationships and parameterized query construction. Raw SQL appears only in fixed aggregate expressions such as SUM, COUNT, DATE_FORMAT, and YEARWEEK; user input is not interpolated into those expressions.

MySQL stores monetary values as DECIMAL(12,2), dates as DATE, identities as unsigned big integers, and state machines as ENUM values. The SQL dump can bootstrap XAMPP directly. The migration can alternatively create and seed the schema, but the already imported live database lacks Laravel's migration ledger.
'@
    Add-Heading '6.6 Authentication and Role Implementation' 2
    Add-BodyBlock @'
AuthController validates email/password, adds status=active to the authentication attempt, regenerates the session after login, and invalidates the session plus CSRF token at logout. Registration creates active staff accounts with a minimum eight-character confirmed password. User password casting is hashed, and registration also explicitly uses Hash::make.

EnsureRole accepts one or more allowed roles and aborts with HTTP 403 when the user is inactive or outside the role set. Routes divide shared and administrator modules. Product writes and customer deletion add controller checks. Role management is therefore enforcement-only: there is no screen to list users, change roles, deactivate accounts, or approve a registration.
'@
    Add-Heading '6.7 Theme System and Charts' 2
    Add-BodyBlock @'
The interface selects light or dark mode from localStorage, with system preference as a fallback in the authenticated layout. CSS variables replace background, surface, text, border, primary, accent, and semantic colors. The settings table stores theme_color, but the layout remaps the default pink value and writes it to --brand while visible components continue to use --primary and --accent; the configurable accent therefore has no effective end-to-end result.

Dashboard charts present six-month paid sales, order-status distribution, and inventory condition. Report pages use a bar chart derived from the current report rows. Chart.js 4.4.3 is loaded from a CDN. If the CDN is unavailable, the pages remain usable as tables and cards but charts do not initialize.
'@
    Add-Heading '6.8 Invoice and POS Development' 2
    Add-BodyBlock @'
The invoice is a standalone Blade page with business settings, customer, order lines, totals, payment details, cashier, and browser print action. The download route returns the rendered HTML as an attachment named rasi-invoice-{id}.html; it is not a PDF generator. POS renders searchable product cards, a client-side cart, customer and payment selection, discount, tax-rate and cash inputs, calculated balance, backend stock validation, order creation, payment creation, and an 80 mm receipt.

Two POS inconsistencies are material. Search and barcode filters reference products.barcode, which does not exist, and any non-empty product search causes a database error. Tax is included in the browser's grand total and in the cash sufficiency calculation, but OrderService persists subtotal minus discount plus delivery without tax. These behaviors are recorded as failed system tests.
'@

    # Chapter 7
    Add-PageBreak
    Add-Heading 'Chapter 7 - Module Implementation' 1
    Add-Heading '7.1 Authentication' 2
    Add-BodyBlock @'
Purpose: establish an authenticated session for an active administrator or staff member. Features include email/password validation, remember-me support, session regeneration, logout invalidation, a demo-credential panel, and public staff registration. The screen is a responsive split layout; the left panel summarizes order, stock, customer, and reporting capabilities.

Workflow: a guest submits credentials, Laravel checks email, password hash, and active status, then redirects to the intended page or dashboard. Invalid credentials return a generic active-user error. The default form visibly pre-populates the demonstration password, which is useful for assessment but unsuitable for production.
'@
    Add-Figure (Join-Path $Screens '01-login.png') 'Rasi Business Suite ERP login and demo-access screen.'

    Add-Heading '7.2 Dashboard' 2
    Add-BodyBlock @'
Purpose: give operational users an immediate business overview. The controller calculates total products, customers and orders; today's orders and paid sales; monthly paid sales; low and out-of-stock products; pending and delivered orders; recent orders and customers; top products; six-month sales; order states; and inventory condition.

Implementation: aggregate Eloquent queries feed cards, tables, and Chart.js datasets. The dashboard screenshot verifies two orders, two customers, four products, LKR 6,950 paid sales for the current day/month, one low-stock item, and one out-of-stock item. The template declares inventoryChart twice; JavaScript initializes only the first matching canvas reliably.
'@
    Add-Figure (Join-Path $Screens '02-dashboard.png') 'Administrator dashboard in dark mode with KPIs and charts.'

    Add-Heading '7.3 Category Management' 2
    Add-BodyBlock @'
Purpose: maintain the product classification list. Administrators can create, search, edit, activate/deactivate, and delete categories. The controller enforces a unique category name and refuses deletion when products exist. Product counts are retrieved with withCount rather than separate queries per row.
'@
    Add-Figure (Join-Path $Screens '04-categories.png') 'Category form and searchable category table.'

    Add-Heading '7.4 Product Management' 2
    Add-BodyBlock @'
Purpose: maintain the fashion catalogue and current stock balance. Features include product name, category, brand, size, color, price, quantity, image, description, lifecycle state, pagination, and filters for search, category, stock condition, and status. Staff can view and filter; administrators can add, edit, upload images, and delete products that have no order history.

Implementation: uploaded files are validated as images up to 2 MB and stored on the public disk. Existing files are removed when replaced or when a deletable product is removed. Missing images display a project-provided SVG shopping-bag placeholder. Stock labels use the configured low-stock threshold.
'@
    Add-Figure (Join-Path $Screens '03-products.png') 'Product catalogue with filters, pricing, stock badges, and administrator actions.'

    Add-Heading '7.5 Customer Management' 2
    Add-BodyBlock @'
Purpose: maintain customer identity and expose transaction history. Both roles can create, search, view, and update customers; only administrators can delete, and any customer with orders is protected. Search covers name, phone, email, and city. A history page loads recent orders and payments through relationships.
'@
    Add-Figure (Join-Path $Screens '05-customers.png') 'Customer form, search, order counts, and history actions.'

    Add-Heading '7.6 Order Management' 2
    Add-BodyBlock @'
Purpose: process customer orders from entry through delivery. Features include customer selection, date, fulfillment and payment states, method, discount, delivery charge, notes, dynamic multi-product lines, captured prices, totals, history, invoice viewing, editing, and status filters.

Workflow: submitted arrays are normalized into line records; products are loaded; quantity is at least one; an entered price or current product price is used; total and grand total are calculated; the order and lines are stored in a transaction; and qualifying status triggers inventory adjustments. Because staff can edit unit price and select payment status directly, deployment should add policy controls if those values require managerial approval.
'@
    Add-Figure (Join-Path $Screens '06-orders.png') 'Order list with fulfillment, payment state, and invoice actions.'

    Add-Heading '7.7 Inventory Management' 2
    Add-BodyBlock @'
Purpose: expose current stock and the reasons it changed. Both roles can filter product balances, inspect alert status, submit a positive or negative adjustment with a note, and review the latest 25 movement records.

Implementation: InventoryService refreshes the product, calculates the new balance, rejects a negative result, updates the product, and creates a log with the post-change balance and authenticated user. The operation is called from orders, purchases, and the inventory controller. The service itself does not open a transaction; callers that coordinate multiple movements do so at a higher level.
'@
    Add-Figure (Join-Path $Screens '07-inventory.png') 'Inventory adjustment, stock-status table, and movement log.'

    Add-Heading '7.8 Supplier and Purchase Modules' 2
    Add-BodyBlock @'
Purpose: represent supply sources and stock receipts. Administrators manage supplier contact, company, product type, and status, then record individual product purchases with quantity, cost, date, and note. Each saved purchase increases stock and each deleted purchase reverses stock before deletion.

The implementation records purchase items without a separate purchase-order header, invoice number, tax, total, or settlement status. It is therefore a stock-receipt register rather than complete procurement accounting.
'@
    Add-Figure (Join-Path $Screens '12-suppliers.png') 'Supplier management interface.'
    Add-Figure (Join-Path $Screens '13-purchases.png') 'Purchase-item entry and purchase history.'

    Add-Heading '7.9 Point of Sale' 2
    Add-BodyBlock @'
Purpose: support fast counter checkout using the same product, customer, order, inventory, and payment records as the wider ERP. The page displays active products, category filtering, cart controls, customer or walk-in selection, four payment methods, discount, tax input, cash received, total, balance, checkout, and reset.

Workflow: the browser builds hidden item arrays; the server validates quantities and current stock, calculates displayed tax and expected cash coverage, creates a confirmed order through OrderService, creates a payment up to the computed POS grand total, and redirects to a thermal receipt. Products with zero stock remain visible and can be added to the cart, but backend validation prevents checkout.
'@
    Add-Figure (Join-Path $Screens '09-pos.png') 'Point-of-sale catalogue and live checkout cart.'

    Add-Heading '7.10 Invoice' 2
    Add-BodyBlock @'
Purpose: provide a printable sales document for an order. The invoice includes the configured shop identity, fallback RF mark or uploaded logo, padded invoice number, date, customer, payment details, cashier, lines, subtotal, discount, delivery, grand total, and footer message.

The title says Tax Invoice, but the order schema contains no tax field and standard orders have no tax calculation. POS tax is also not persisted. The invoice is therefore visually complete but should not be treated as a tax-compliant fiscal document until tax rules, identifiers, and storage are implemented for the relevant jurisdiction.
'@
    Add-Figure (Join-Path $Screens '10-invoice.png') 'Printable order invoice generated from live order data.'

    Add-Heading '7.11 Reports' 2
    Add-BodyBlock @'
Purpose: transform operational data into summaries for administrators. The report selector covers daily, weekly, and monthly sales; product list; customer list; stock availability; low stock; orders; and payments. Filters include date range and search where applicable. Each result provides three summary cards, a chart, a quick visible-row filter, a table, print, and CSV export.

Sales reports exclude cancelled orders but do not require payment_status=Paid, whereas dashboard sales include only paid orders. This semantic difference must be understood when reconciling figures. Standard report charts use a fallback value of one when the last displayed column is nonnumeric, which makes some catalogue charts counts rather than meaningful measures.
'@
    Add-Figure (Join-Path $Screens '08-reports.png') 'Daily sales report with filters, summaries, chart, table, print, and CSV export.'

    Add-Heading '7.12 Payment Management' 2
    Add-BodyBlock @'
Purpose: record and remove order payments and keep order payment status synchronized. Administrators select a recent order, date, method, amount, entry status, and note. The payment automatically receives the order customer and current user. Deleting a payment recalculates status from the remaining sum.
'@
    Add-Figure (Join-Path $Screens '14-payments.png') 'Payment-entry form and payment history.'

    Add-Heading '7.13 Settings' 2
    Add-BodyBlock @'
Purpose: maintain the shop name, contact information, currency, low-stock threshold, logo, address, invoice footer, and theme-color value. Only the first settings row is used. Uploaded logos replace prior files on the public disk. Currency and stock threshold are consumed broadly; contact details and footer feed invoices.
'@
    Add-Figure (Join-Path $Screens '11-settings.png') 'Administrator system settings and branding controls.'

    Add-Heading '7.14 Role Management' 2
    Add-BodyBlock @'
The application implements role-based access but not role administration. The users.role enum accepts only admin or staff. New public registrations are always active staff. The default database seed creates one administrator and one staff account. There is no user index, role assignment, deactivation form, password reset, or permission matrix. Any description of a richer role-management module would be inaccurate.
'@

    # Chapter 8
    Add-PageBreak
    Add-Heading 'Chapter 8 - User Interface Design' 1
    Add-Heading '8.1 Layout and Navigation' 2
    Add-BodyBlock @'
Authenticated pages use a two-column application shell: a 264 px sticky sidebar and a flexible main panel. The sidebar contains the RF fallback mark, suite title, role-filtered links, active-route highlighting, and logout. A sticky top bar supplies a mobile menu control, business name, page title, theme toggle, and user role chip. Content pages use consistent page headings, action toolbars, filters, forms, cards, and tables.
'@
    Add-Heading '8.2 Cards, Forms, Tables and Buttons' 2
    Add-BodyBlock @'
Stat cards pair a gradient icon block with an uppercase label and large value. Forms use two-column grids that collapse on narrow screens; labels are uppercase and fields share focus styling. Data tables have shaded headings, row hover states, horizontal overflow, badges, and pagination. Buttons use primary, dark, accent, ghost, and danger semantics with consistent radius, padding, icons, and hover motion. Destructive forms are intercepted by SweetAlert when the external script is available.
'@
    Add-Heading '8.3 Typography and Color System' 2
    Add-BodyBlock @'
The running application loads Inter from Google Fonts and falls back to system sans-serif fonts. Light mode uses a pale gray background, white surfaces, dark slate text, blue primary, teal accent, and green/amber/red semantic colors. Dark mode replaces backgrounds and surfaces with deep slate while preserving contrast through lighter text and brighter accents. The academic report intentionally uses Times New Roman and black text as separately specified.
'@
    Add-Heading '8.4 Responsive Design' 2
    Add-BodyBlock @'
At widths below 1120 px, four-column KPI and quick-action grids become two columns, report filters simplify, dashboard charts become single-column, and POS checkout loses its sticky two-column placement. Below 860 px, the application becomes one column, the sidebar moves off-canvas, user details are hidden, padding is reduced, forms and grids become single-column, order lines reorganize, and POS cart rows simplify. Tables retain horizontal scrolling to protect column readability.
'@
    Add-Heading '8.5 Light Mode and Dark Mode' 2
    Add-BodyBlock @'
The guest layout defaults to light unless a prior local preference exists. The authenticated layout checks localStorage and then the browser's preferred color scheme. The shared JavaScript updates the HTML and body data-theme attributes, stores the preference, and changes the theme button icon and accessible label. Screenshots were captured under both light and dark states, confirming the implemented modes.
'@
    Add-Heading '8.6 Charts and Print Design' 2
    Add-BodyBlock @'
Chart containers have explicit heights, responsive sizing, limited ticks, low-contrast grid lines, and bottom legends. Invoice output uses a centered A4-friendly card with print actions hidden by print media rules. The receipt uses an 80 mm width, monospace typography, dashed rules, and a dedicated @page rule. The project does not implement special print resizing hooks for Chart.js, so printed report charts may depend on browser behavior.
'@
    Add-Table 'UI design consistency audit' @('Element','Implemented convention','Observation') @(
        @('Navigation','Persistent role-sensitive sidebar','Clear hierarchy; mobile overlay has no explicit backdrop or focus trap'),
        @('Feedback','Inline validation plus SweetAlert flash/confirmations','CDN failure falls back unevenly; confirmation forms submit normally only when SweetAlert is absent'),
        @('Forms','Shared field, input, select and textarea classes','Many labels lack for/id associations'),
        @('Tables','Shared data-table with scrolling and hover','Minimum width supports desktop detail; mobile requires horizontal scroll'),
        @('Accessibility','Semantic buttons, titles, some aria labels, visible focus border','No formal WCAG audit, skip link, focus trap, or automated accessibility test'),
        @('Branding','RF fallback mark, configurable logo, shop name','Stored theme accent is not effectively applied to component colors')
    ) 9

    # Chapter 9
    Add-PageBreak
    Add-Heading 'Chapter 9 - Testing' 1
    Add-Heading '9.1 Test Strategy' 2
    Add-BodyBlock @'
Verification used four evidence levels. Unit testing checks isolated code behavior; the repository contains one basic PHPUnit unit assertion. Feature testing boots Laravel with routes, authentication, views, and a database; three feature tests cover guest redirection, administrator dashboard access, and staff POS access. Integration checks inspect service transactions, relationships, foreign keys, exports, and role boundaries. System checks run the application in Chrome against MySQL and verify rendered pages, HTTP status, live data, and response time.

Formal UAT requires named business users, agreed acceptance criteria, realistic scripts, signatures, and issue disposition. None were supplied. Browser verification in this report is technical acceptance evidence, not a substitute for stakeholder UAT.
'@
    Add-Heading '9.2 Automated Test Results' 2
    Add-Table 'Repository automated tests' @('Test','Type','Expected','Actual','Status') @(
        @('test_that_true_is_true','Unit','Boolean assertion is true','Passed','Pass'),
        @('test_guest_is_redirected_to_login','Feature','Guest dashboard request redirects to login','Passed','Pass'),
        @('test_admin_can_view_dashboard','Feature','Seeded admin receives dashboard and sees Business Overview','Passed','Pass'),
        @('test_authenticated_user_can_view_pos_page','Feature','Active staff receives POS view','Passed','Pass')
    ) 9
    Add-Paragraph 'Execution result: 4 tests passed, 7 assertions, duration 2.506 seconds.' 'Normal' $wdAlignLeft $true

    Add-Heading '9.3 Integration and System Test Cases' 2
    Add-Table 'Verified functional and non-functional test cases' @('ID','Test case','Expected result','Actual result','Status') @(
        @('TC-01','Valid administrator login','Redirect to dashboard with authenticated session','Dashboard loaded in isolated Chrome session','Pass'),
        @('TC-02','Guest opens dashboard','Redirect to login','Automated feature test passed','Pass'),
        @('TC-03','Staff opens categories/reports/settings','HTTP 403','Each route returned 403','Pass'),
        @('TC-04','Staff opens product-create page','HTTP 403','Controller returned 403','Pass'),
        @('TC-05','Administrator module pages','HTTP 200 and correct view','Dashboard, products, customers, orders, inventory, reports, POS, invoice and settings returned 200','Pass'),
        @('TC-06','CSV report export','Download CSV response','HTTP 200, text/csv, 47 bytes for selected sample','Pass'),
        @('TC-07','Invoice download','Attachment response','HTTP 200 with rasi-invoice-1.html attachment','Pass'),
        @('TC-08','Confirmed seeded order stock','Stock decreases and log is recorded','Dress balance 13 with -1 sale movement','Pass'),
        @('TC-09','POS seeded sale','Order, payment and stock movement share references','Walk-in order #2, payment, and inventory movement present','Pass'),
        @('TC-10','Negative stock guard','Reject adjustment below zero','InventoryService raises validation exception by code path','Pass by inspection'),
        @('TC-11','POS product search','Return filtered products','HTTP 500: products.barcode column not found','Fail - open defect'),
        @('TC-12','POS tax persistence','Persist the same grand total shown to cashier','OrderService excludes tax from persisted grand_total','Fail - open defect'),
        @('TC-13','Dashboard inventory charts','Both declared inventory locations initialize','Duplicate inventoryChart ID means only first match is initialized','Fail - open defect'),
        @('TC-14','Theme color setting','Saved accent changes application components','Value stored but components use other variables','Fail - open defect'),
        @('TC-15','Migration status','Laravel recognizes applied migration','Migration table not found after SQL import','Partial - deployment issue'),
        @('TC-16','Responsive layout rules','Desktop grids collapse at documented breakpoints','CSS rules verified; no full device-lab certification','Pass by inspection'),
        @('TC-17','Browser rendering','Core pages render in a modern browser','Chrome 149 captures verified','Pass for Chrome only')
    ) 8

    Add-Heading '9.4 Performance Test Results' 2
    Add-Table 'Local authenticated HTML response-time sample' @('Route','HTTP','Average ms','Minimum ms','Maximum ms') @(
        @('/dashboard','200','178.3','145.5','210.6'),
        @('/products','200','139.9','124.8','160.2'),
        @('/customers','200','124.4','120.3','130.5'),
        @('/orders','200','65.9','62.4','69.5'),
        @('/inventory','200','105.7','80.2','134.4'),
        @('/reports','200','105.3','64.6','131.7'),
        @('/pos','200','101.2','76.9','149.0'),
        @('/orders/1/invoice','200','93.0','52.6','118.1'),
        @('/settings','200','58.3','36.9','89.9')
    ) 9
    Add-Paragraph 'Method note: three sequential Invoke-WebRequest samples per route on the local development machine, authenticated as administrator, against MySQL. The sample measures server HTML response only; it is not a concurrency, network, browser-paint, or production load benchmark.' 'Normal' $wdAlignJustify $false $true

    Add-Heading '9.5 Bug Fixes and Defect Disposition' 2
    Add-BodyBlock @'
Several reliability controls already present in the implementation function as preventive fixes: transaction-wrapped order and purchase changes, restoration of prior order stock before edit, negative-stock validation, dependent-record deletion guards, payment-state resynchronization, session regeneration, CSRF middleware, and escaped Blade output.

The report-generation task did not authorize changes to application behavior, so newly found defects were not silently patched. The barcode schema/query mismatch, tax persistence mismatch, duplicate chart identifier, ineffective theme accent, and absent migration ledger remain open and are prioritized in Chapter 13. This preserves the requested distinction between actual implementation and recommended correction.
'@

    # Chapter 10
    Add-PageBreak
    Add-Heading 'Chapter 10 - Security' 1
    Add-Heading '10.1 Authentication' 2
    Add-BodyBlock @'
Laravel session authentication verifies email, password hash, and active status. Successful login regenerates the session identifier, reducing fixation risk. Logout removes the authentication state, invalidates the session, and regenerates the CSRF token. Remember-me support uses Laravel's remember token. The application does not implement MFA, email verification, password reset, login throttling specific to the route, or account lockout.
'@
    Add-Heading '10.2 Authorization and Role Permissions' 2
    Add-BodyBlock @'
Authorization combines auth middleware with EnsureRole. Shared routes require admin or staff; master-data and reporting routes require admin. UI links are also conditional. Product writes and customer deletion add controller checks. Server checks, not hidden links, provide the actual control. The permission model is coarse and hard-coded, with no branch, record ownership, approval level, or per-action permission table.
'@
    Add-Table 'Implemented role permission matrix' @('Capability','Administrator','Staff') @(
        @('Dashboard','Allowed','Allowed'),
        @('View products','Allowed','Allowed'),
        @('Create/edit/delete products','Allowed','Denied by controller'),
        @('Categories','Allowed','Denied'),
        @('Customers create/read/update','Allowed','Allowed'),
        @('Customer delete','Allowed when no order history','Denied'),
        @('Orders and invoices','Allowed','Allowed'),
        @('POS and receipts','Allowed','Allowed'),
        @('Inventory adjustments','Allowed','Allowed'),
        @('Suppliers and purchases','Allowed','Denied'),
        @('Payments','Allowed','Denied'),
        @('Reports and CSV','Allowed','Denied'),
        @('Settings','Allowed','Denied')
    ) 9

    Add-Heading '10.3 Password Hashing and Session Management' 2
    Add-BodyBlock @'
User.password is cast as hashed, and registration uses Hash::make. Seeded passwords are also created with Laravel hashing rather than stored in plain text. The actual hashes are not exposed in this report. File-backed sessions are configured in the inspected local environment. Production must use HTTPS, secure cookie settings, a protected APP_KEY, appropriate session lifetime, and a non-debug environment.
'@
    Add-Heading '10.4 Validation and SQL Injection Prevention' 2
    Add-BodyBlock @'
Controllers validate required fields, formats, numeric minimums, enum membership, database existence, uniqueness, file type, and file size before persistence. Eloquent and the query builder bind values rather than concatenating user input into SQL. Report grouping uses fixed developer-selected expressions. Search values are passed as bound LIKE parameters. These patterns materially reduce SQL-injection exposure.
'@
    Add-Heading '10.5 XSS and CSRF Protection' 2
    Add-BodyBlock @'
Blade double-brace expressions escape output by default, and the reviewed views use this form for database and request values. State-changing forms include the @csrf directive; Laravel's web middleware validates the token. The POS JavaScript inserts product names into template literals using innerHTML. Those names originate from administrator-maintained data escaped into HTML data attributes, but a safer implementation would build DOM nodes or encode JavaScript values explicitly to reduce stored-XSS risk.
'@
    Add-Heading '10.6 Security Gaps and Production Controls' 2
    Add-Table 'Security gap assessment' @('Gap','Risk','Required control') @(
        @('APP_DEBUG=true in local environment','Detailed errors may disclose paths, SQL and configuration','Set APP_ENV=production and APP_DEBUG=false before deployment'),
        @('Default demo credentials and prefilled password','Immediate unauthorized access if unchanged','Remove prefill/help panel and rotate all credentials'),
        @('Public active staff registration','Any visitor can create an operational account','Disable registration or add administrator approval/invitation'),
        @('No explicit login rate limiter','Credential stuffing/brute force exposure','Apply Laravel throttle middleware and monitoring'),
        @('No user/role administration','Difficult offboarding and least-privilege maintenance','Add secured user lifecycle and permission management'),
        @('Staff may adjust stock and edit order prices','Fraud/error control weakness','Add approvals, variance limits, and audit events'),
        @('CDN scripts/styles without local fallback or SRI','Supply-chain and availability exposure','Pin, self-host or use integrity/crossorigin attributes'),
        @('No general audit log','Changes outside inventory are not attributable over time','Add immutable entity/action audit logging'),
        @('No automated backup/restore verification','Data-loss risk','Schedule encrypted backups and periodic restore tests')
    ) 8.5

    # Chapter 11
    Add-PageBreak
    Add-Heading 'Chapter 11 - Reports' 1
    Add-Heading '11.1 Daily, Weekly and Monthly Sales Reports' 2
    Add-BodyBlock @'
Sales reports group non-cancelled orders by DATE(order_date), YEARWEEK(order_date,1), or DATE_FORMAT(order_date,'%Y-%m'). They display period, order count, sales total, date-range cards, chart values, and CSV rows. Weekly and monthly grouping expressions are MySQL-specific. The dashboard instead sums paid orders, so dashboard and report totals answer different questions: collected sales versus non-cancelled order value.
'@
    Add-Heading '11.2 Inventory and Product Reports' 2
    Add-BodyBlock @'
The Product List Report shows product, category, brand, selling price, stock, and status, with summary counts, total inventory units, and inventory value calculated at selling price. Stock Availability and Low Stock reports show product, category, balance, derived stock label, and price. Low stock includes zero quantities because its query selects stock_quantity <= configured threshold.
'@
    Add-Heading '11.3 Customer and Order Reports' 2
    Add-BodyBlock @'
The Customer List Report returns contact fields, city, order count, number of customers with orders, and optional search scope. The Order Report filters by date range and customer-name search, then displays invoice number, date, customer, grand total, order state, and payment state. It summarizes count, grand total, and pending orders.
'@
    Add-Heading '11.4 Invoice and Payment Report' 2
    Add-BodyBlock @'
Invoices are generated per order as printable HTML and downloadable HTML attachments. The Payment Report filters payment_date and customer, displays payment identifier, date, customer, method, amount and status, and summarizes payment count and total paid. Because payments can be partial and an order can have multiple entries, payment totals are not interchangeable with order grand totals.
'@
    Add-Heading '11.5 Business Analytics' 2
    Add-BodyBlock @'
The dashboard provides near-real-time operational analytics: counts, current-day and month paid sales, stock alerts, six-month trend, order-state mix, recent entities, and top products. Reports provide filtered and exportable management views. The analytics remain descriptive rather than predictive: no forecast model, cohort analysis, margin calculation, cost-of-goods measure, channel attribution, or multi-branch comparison is implemented.
'@
    Add-Table 'Implemented report catalogue' @('Report','Primary source','Filters','Output') @(
        @('Daily sales','orders','start/end date','Cards, bar chart, table, CSV, print'),
        @('Weekly sales','orders','start/end date','Cards, bar chart, table, CSV, print'),
        @('Monthly sales','orders','start/end date','Cards, bar chart, table, CSV, print'),
        @('Products','products + categories','search product/brand','Counts, value, chart, table, CSV'),
        @('Customers','customers + order counts','search name/phone','Counts, table, CSV'),
        @('Stock availability','products + categories','search product/brand','Stock status, table, CSV'),
        @('Low stock','products + categories','search product/brand','Threshold summary, table, CSV'),
        @('Orders','orders + customers','date range/customer','Totals, states, table, CSV'),
        @('Payments','payments + customers','date range/customer','Total paid, methods, table, CSV'),
        @('Invoice','order + customer + lines + payments','order identifier','Printable and downloadable HTML'),
        @('POS receipt','order + customer + lines','order identifier','Printable 80 mm HTML receipt')
    ) 8.5

    # Chapter 12
    Add-PageBreak
    Add-Heading 'Chapter 12 - Performance Analysis' 1
    Add-Heading '12.1 Observed Performance' 2
    Add-BodyBlock @'
The local response sample in Chapter 9 shows that all normal administrator pages returned within 211 ms at the server level, with route averages between 58.3 ms and 178.3 ms. These figures are suitable for development evidence but cannot predict production performance under network latency, concurrent cashiers, larger data volumes, slow disks, or external CDN delay.
'@
    Add-Heading '12.2 Database Efficiency' 2
    Add-BodyBlock @'
The schema indexes role, status, product names, stock quantity, customer contact fields, order dates and states, purchase and payment dates, movement type and references, and other common filters. Controllers use pagination for products, categories, customers, orders, inventory balances, suppliers, purchases, and payments. Relationships are usually eager loaded for displayed lists, reducing classic per-row query behavior.

Growth risks remain. Dashboard construction issues many independent aggregate queries. Reports load all matching rows without pagination before rendering and exporting. POS loads every matching active product. Erp.money repeatedly calls Erp.settings, and that helper performs Setting::first each time without request-level caching; a table with many monetary cells can therefore repeat the same settings query. These areas should be profiled with realistic data.
'@
    Add-Heading '12.3 Frontend and Asset Optimization' 2
    Add-BodyBlock @'
Production CSS and JavaScript are single, directly served files, keeping the local asset path simple. Product images are not resized or optimized by the application. Charts, icons, fonts, and alerts depend on multiple external CDNs and add network requests. A production build should self-host or bundle critical assets, optimize images, add cache headers, compress responses, and use an asset versioning strategy.
'@
    Add-Heading '12.4 Responsive Design and Browser Compatibility' 2
    Add-BodyBlock @'
The application uses broadly supported grid, flex, CSS variables, media queries, canvas, localStorage, fetch-independent form submissions, and standard HTML controls. Chrome 149 was used for verified captures. Edge, Firefox, Safari, mobile browsers, assistive technologies, print drivers, and touch devices were not formally executed, so cross-browser compatibility remains a requirement rather than a certified result. color-mix usage may require particular attention on older browsers.
'@
    Add-Heading '12.5 Optimization Recommendations' 2
    Add-Bullet 'Cache the settings object once per request and consider application caching with invalidation on update.'
    Add-Bullet 'Replace repeated dashboard queries with conditional aggregates or a cached summary where data volume warrants it.'
    Add-Bullet 'Paginate large report views and stream export queries with cursor/chunk processing.'
    Add-Bullet 'Add composite indexes after reviewing EXPLAIN plans for real report filters.'
    Add-Bullet 'Lazy-load and resize product images; use WebP where appropriate.'
    Add-Bullet 'Bundle or self-host critical fonts, icons, Chart.js, and SweetAlert assets.'
    Add-Bullet 'Run load tests for expected concurrent users and database size before production acceptance.'

    # Chapter 13
    Add-PageBreak
    Add-Heading 'Chapter 13 - Challenges, Solutions and Lessons Learned' 1
    Add-Heading '13.1 Evidence Limitation' 2
    Add-BodyBlock @'
The first documentation challenge was the absence of proposal metadata, institutional details, process records, logos, version history, and formal acceptance documents. The solution in this report is strict evidence labelling: source and runtime facts are presented as verified; architecture rationale is identified as analysis; historical claims are not invented; and unavailable cover fields are explicitly marked.
'@
    Add-Heading '13.2 Maintaining Stock Integrity' 2
    Add-BodyBlock @'
Orders may move between non-stock and stock-reducing states, and edits can change both state and line quantities. The implementation addresses this by restoring previously reduced stock before replacing an order, reapplying stock only for qualifying status, wrapping the process in a transaction, rejecting negative stock, and logging each adjustment. The lesson is that inventory must be treated as a state-transition problem rather than a simple form field.
'@
    Add-Heading '13.3 Reusing the Order Domain for POS' 2
    Add-BodyBlock @'
Reusing OrderService avoids a separate POS sales ledger and keeps invoices, payments, inventory, customers, and reports connected. The unresolved tax mismatch demonstrates the corresponding lesson: shared services require a complete shared monetary model. A field calculated only in the browser or POS controller cannot be reliable if the common service and schema do not store it.
'@
    Add-Heading '13.4 Role Simplicity versus Control' 2
    Add-BodyBlock @'
Two roles make navigation and middleware straightforward. They also concentrate powerful actions: staff may alter stock and order prices, while public registration immediately creates active staff. The lesson is that UI simplicity must be balanced with approval, user lifecycle, audit, and least-privilege requirements before operational deployment.
'@
    Add-Heading '13.5 Schema and Interface Synchronization' 2
    Add-BodyBlock @'
The POS interface advertises barcode search without a barcode field, and settings advertise theme color without effective component consumption. These are examples of cross-layer drift. The corrective lesson is to trace each requirement through schema, validation, service, controller, UI, test, and report output, and to add regression tests at that boundary.
'@
    Add-Heading '13.6 Prioritized Open Issues' 2
    Add-Table 'Recommended defect priority and resolution' @('Priority','Issue','Recommended solution','Acceptance evidence') @(
        @('P1','POS search queries absent barcode column','Add nullable unique/indexed barcode or remove barcode queries and UI; migrate existing DB','Search and barcode feature tests return 200 with correct products'),
        @('P1','POS tax not persisted','Add tax_rate/tax_amount or tax-line model; calculate only server-side; include invoice/receipt','POS total, payment, order, invoice and report reconcile'),
        @('P1','Production security defaults','Disable debug, rotate credentials, disable/approve registration, add throttling','Security configuration review and penetration tests'),
        @('P2','Duplicate inventoryChart identifier','Remove duplicate block or assign unique IDs and datasets','Both intended charts render with no duplicate IDs'),
        @('P2','Theme color ineffective','Use --brand in component rules or map saved value to primary variables','Saved accent visibly applies after refresh'),
        @('P2','No migration ledger in imported DB','Baseline migration state or standardize deployment on migrate:fresh --seed','artisan migrate:status reports expected state'),
        @('P3','Uncached settings lookup','Share/cache settings per request and invalidate after update','Query count drops without stale values'),
        @('P3','Limited automated coverage','Add service, authorization, validation, reporting and browser tests','CI passes comprehensive regression suite')
    ) 8

    # Chapter 14
    Add-PageBreak
    Add-Heading 'Chapter 14 - Conclusion' 1
    Add-Heading '14.1 Project Summary' 2
    Add-BodyBlock @'
Rasi Business Suite ERP is a coherent, working Laravel/MySQL application for the central operations of Rasi Fashion World. It unifies catalogue and category maintenance, customer records, order entry, POS, inventory, suppliers, purchase items, payments, invoices, receipts, settings, charts, and reports behind authenticated role-sensitive navigation. Its strongest technical feature is the explicit treatment of stock movements across orders, purchases, adjustments, and order edits.
'@
    Add-Heading '14.2 Objectives Achieved' 2
    Add-BodyBlock @'
The project achieves the principal objectives of centralized operational data, administrator/staff access, searchable master data, multi-line orders, stock tracking, customer history, supplier receipts, payment status, management reporting, CSV export, and print output. Live pages, database records, route inspection, browser captures, and tests substantiate those achievements.

Achievement is not absolute. Barcode search, POS tax accounting, duplicate chart markup, theme-color application, production authentication controls, migration tracking, and broad automated/UAT coverage remain incomplete. The system should therefore be viewed as a strong assessed project and a viable controlled pilot after remediation, not yet a certified production financial platform.
'@
    Add-Heading '14.3 Business Benefits' 2
    Add-BodyBlock @'
For a small fashion retailer, the implemented system can reduce duplicate entry, make stock changes explainable, connect sales to customers and payments, provide immediate low-stock visibility, accelerate counter billing, and make common management summaries available without manual consolidation. Because the source is project-owned and modular, future changes can be tailored directly to Rasi Fashion World's processes.
'@

    # Chapter 15
    Add-PageBreak
    Add-Heading 'Chapter 15 - Future Enhancements' 1
    Add-BodyBlock @'
Future work must begin with the P1 and P2 corrections in Chapter 13. The following capabilities are enhancements, not claims about the current system.
'@
    Add-Table 'Future enhancement roadmap' @('Enhancement','Value','Required foundation') @(
        @('Barcode scanner','Fast item lookup and reduced cashier entry','Add barcode/SKU schema, uniqueness, labels, search tests and scanner input handling'),
        @('QR payment','Fast digital checkout','Payment-provider integration, signed callbacks, reconciliation and refund states'),
        @('Email notifications','Invoices, order updates and alerts','Mail transport, templates, queues, delivery logs and consent'),
        @('SMS notifications','Status and stock alerts','SMS provider, templates, cost controls and opt-in records'),
        @('Mobile application','Dedicated cashier/management experience','Secured REST API, token lifecycle, offline/conflict strategy and device testing'),
        @('Cloud synchronization','Availability across locations','Hosted architecture, tenancy/branch model, encrypted transport, conflict and backup design'),
        @('AI analytics','Demand and stock recommendations','Clean historical data, feature engineering, evaluation, explainability and human approval'),
        @('BI dashboard','Deeper margin, cohort and channel analysis','Cost model, dimensional reporting data, governed metrics and refresh process'),
        @('Multi-branch ERP','Branch stock, transfers and consolidated reporting','branches/warehouses schema, scoped permissions, transfer documents and numbering'),
        @('REST API','Integration and mobile access','Versioned resources, authentication, authorization, rate limits, documentation and tests'),
        @('Supplier portal','Supplier catalogue and purchase collaboration','Supplier identities, approvals, document exchange and audit'),
        @('Customer portal','Order status, invoices and profile self-service','Customer authentication, privacy controls, secure ownership checks and notifications')
    ) 8.5
    Add-Heading '15.1 Recommended Delivery Sequence' 2
    Add-BodyBlock @'
Phase 1 should correct barcode, tax, chart, theme, migration, credential, and registration issues and expand tests. Phase 2 should introduce user administration, audit logging, backups, stocktake/returns, and procurement documents. Phase 3 should add barcode hardware and communication integrations. Phase 4 can then introduce APIs, portals, multi-branch operation, cloud deployment, BI, and carefully governed AI analytics. This order protects data integrity before increasing connectivity and scale.
'@

    # References
    Add-PageBreak
    Add-Heading 'References' 1
    Add-Heading 'Official Documentation and Product Sources' 2
    $references = @(
        '[1] Microsoft, "Dynamics 365 Business Central," official product overview, accessed 28 June 2026. https://www.microsoft.com/en-us/dynamics-365/products/business-central',
        '[2] Laravel, "Validation - Laravel 13.x," accessed 28 June 2026. https://laravel.com/docs/13.x/validation',
        '[3] Odoo, "Inventory management software" and Inventory documentation, accessed 28 June 2026. https://www.odoo.com/app/inventory and https://www.odoo.com/documentation/18.0/applications/inventory_and_mrp/inventory.html',
        '[4] PHP Documentation Group, "What is PHP and what can it do?" PHP Manual, accessed 28 June 2026. https://www.php.net/manual/en/introduction.php',
        '[5] Laravel, "Authentication" and "Hashing - Laravel 13.x," accessed 28 June 2026. https://laravel.com/docs/13.x/authentication and https://laravel.com/docs/13.x/hashing',
        '[6] Oracle, "Introduction to InnoDB," MySQL 8.4 Reference Manual, accessed 28 June 2026. https://dev.mysql.com/doc/refman/8.4/en/innodb-introduction.html',
        '[7] Oracle, "FOREIGN KEY Constraints," MySQL 8.4 Reference Manual, accessed 28 June 2026. https://dev.mysql.com/doc/refman/8.4/en/create-table-foreign-keys.html',
        '[8] Chart.js, "Responsive Charts," accessed 28 June 2026. https://www.chartjs.org/docs/latest/configuration/responsive.html',
        '[9] SAP, "SAP Business One - ERP Software for Small Businesses," accessed 28 June 2026. https://www.sap.com/uk/products/erp/business-one.html',
        '[10] Oracle NetSuite, "NetSuite ERP," official data sheet, accessed 28 June 2026. https://www.netsuite.com/portal/assets/pdf/ds-netsuite-erp-emea.pdf',
        '[11] Zoho, "Real-time inventory management - Zoho Inventory," accessed 28 June 2026. https://www.zoho.com/inventory/real-time-inventory-management/'
    )
    foreach ($ref in $references) { Add-Paragraph $ref 'Normal' $wdAlignLeft }

    Add-Heading 'Books and Research Literature' 2
    $research = @(
        '[12] E. Monk and B. Wagner, Concepts in Enterprise Resource Planning, 4th ed. Boston: Cengage Learning, 2013.',
        '[13] H. Klaus, M. Rosemann, and G. G. Gable, "What is ERP?" Information Systems Frontiers, vol. 2, pp. 141-162, 2000. doi:10.1023/A:1026543906354.',
        '[14] F. R. Jacobs and F. C. Weston, "Enterprise resource planning - A brief history," Journal of Operations Management, vol. 25, no. 2, pp. 357-363, 2007. doi:10.1016/j.jom.2006.11.005.',
        '[15] W. H. DeLone and E. R. McLean, "The DeLone and McLean model of information systems success: A ten-year update," Journal of Management Information Systems, vol. 19, no. 4, pp. 9-30, 2003. doi:10.1080/07421222.2003.11045748.',
        '[16] T. H. Davenport, "Putting the enterprise into the enterprise system," Harvard Business Review, vol. 76, no. 4, pp. 121-131, 1998.',
        '[17] K. C. Laudon and J. P. Laudon, Management Information Systems: Managing the Digital Firm, 16th ed. Pearson, 2020.'
    )
    foreach ($ref in $research) { Add-Paragraph $ref 'Normal' $wdAlignLeft }

    Add-Heading 'Project Artifacts' 2
    Add-Paragraph '[18] Rasi Business Suite ERP source code, Laravel project workspace, inspected 28 June 2026.' 'Normal' $wdAlignLeft
    Add-Paragraph '[19] erp_0972.sql, MySQL schema and sample data export, 20,881 bytes, SHA-256 63A49E9C7DB52DD82A79649D6C1A864BD7FA3260086F3E6174446654F42621B5.' 'Normal' $wdAlignLeft

    # Appendices
    Add-PageBreak
    Add-Heading 'Appendix A - Database Schema Summary' 1
    Add-Table 'Database table purpose and live row count' @('Table','Purpose','Live rows on 28 June 2026') @(
        @('users','Authenticated users, role and status','3'),
        @('categories','Product classification','6'),
        @('products','Catalogue and stock balance','4'),
        @('customers','Customer contact records','2'),
        @('orders','Sales order headers','2'),
        @('order_items','Sales order lines','2'),
        @('suppliers','Supplier master data','1'),
        @('purchase_items','Supplier stock receipts','0'),
        @('payments','Order/customer payments','2'),
        @('inventory_logs','Stock movement audit','3'),
        @('settings','Shop configuration','1')
    ) 9
    Add-Paragraph 'The complete table and column definition is documented in Chapter 5. The executable sources are database/migrations/2026_06_28_000000_create_rasi_erp_tables.php and erp_0972.sql.'

    Add-PageBreak
    Add-Heading 'Appendix B - Folder Structure' 1
    Add-BodyBlock @'
rasi-fashion-erp/

app/Http/Controllers - module request handling
app/Http/Middleware - custom role authorization
app/Models - 11 Eloquent models
app/Services - order and inventory domain services
app/Support - ERP settings and formatting helper
bootstrap and config - Laravel bootstrap and runtime configuration
database/migrations - complete business schema
database/seeders - accounts and demonstration records
public/assets - directly served CSS, JavaScript and placeholder image
resources/views - Blade layouts, modules, invoice and receipt
routes/web.php - 49 application routes
storage - logs, sessions, cached views and public uploads
tests - unit and feature tests
vendor - Composer dependencies
'@

    Add-PageBreak
    Add-Heading 'Appendix C - Installation Guide' 1
    Add-Paragraph 'Prerequisites' 'Normal' $wdAlignLeft $true
    Add-Bullet 'PHP 8.3 or later with required Laravel extensions.'
    Add-Bullet 'Composer 2.x.'
    Add-Bullet 'MySQL or MariaDB; Apache/XAMPP or the Laravel development server.'
    Add-Bullet 'A writable storage directory and a configured .env file.'
    Add-Paragraph 'Installation steps' 'Normal' $wdAlignLeft $true
    Add-Paragraph '1. Copy rasi-fashion-erp to the intended web root or development directory.'
    Add-Paragraph '2. Run composer install when vendor is absent.'
    Add-Paragraph '3. Copy .env.example to .env and run php artisan key:generate.'
    Add-Paragraph '4. Set APP_URL and the MySQL DB_HOST, DB_PORT, DB_DATABASE=erp_0972, DB_USERNAME and DB_PASSWORD values.'
    Add-Paragraph '5. Choose one database method: create erp_0972 and import erp_0972.sql; or run php artisan migrate:fresh --seed on an empty database. Do not mix the two methods without a migration-baseline plan.'
    Add-Paragraph '6. Run php artisan storage:link.'
    Add-Paragraph '7. Confirm storage and bootstrap/cache are writable by the web process.'
    Add-Paragraph '8. For development, run php artisan serve. For XAMPP, point the application entry to public/index.php or use the included root entry arrangement.'
    Add-Paragraph '9. Sign in with a temporary seeded account, change credentials immediately, and disable public registration and debug mode for production.'
    Add-Paragraph '10. Run php artisan test and verify critical routes, database connection, file upload, invoice print, and CSV download.'
    Add-Paragraph 'Vite note: npm install and npm run build are available for the scaffolded resources, but the implemented layouts load public/assets directly and currently do not require the Vite bundle.' 'Normal' $wdAlignJustify $false $true

    Add-PageBreak
    Add-Heading 'Appendix D - User Manual' 1
    Add-Paragraph 'Staff workflow' 'Normal' $wdAlignLeft $true
    Add-Paragraph '1. Sign in with an active staff account.'
    Add-Paragraph '2. Review dashboard KPIs and stock alerts.'
    Add-Paragraph '3. Use Products to search catalogue and stock availability.'
    Add-Paragraph '4. Use Customers to add or update a customer and open order/payment history.'
    Add-Paragraph '5. Use Orders to create a multi-line order. Select Pending when stock should not yet reduce; Confirmed, Packed, or Delivered reduces stock.'
    Add-Paragraph '6. Use POS for a counter sale. Select products, customer or walk-in, method, discount, and cash received. Keep tax at zero until the documented tax defect is corrected.'
    Add-Paragraph '7. Print an order bill or POS receipt from the resulting document page.'
    Add-Paragraph '8. Use Inventory to inspect stock and submit a documented adjustment. Never use adjustment to hide a purchasing or sales error.'
    Add-Paragraph '9. Use Logout when the session is complete.'
    Add-Paragraph 'Known user caution: do not use POS search or barcode fields until products.barcode and related tests are implemented; browsing the unfiltered POS catalogue remains functional.' 'Normal' $wdAlignJustify $true

    Add-PageBreak
    Add-Heading 'Appendix E - Administrator Manual' 1
    Add-Paragraph 'Administrator responsibilities' 'Normal' $wdAlignLeft $true
    Add-Bullet 'Maintain categories before assigning them to products.'
    Add-Bullet 'Create and update products, images, prices, attributes, state, and opening stock.'
    Add-Bullet 'Maintain suppliers and use Purchase Items so received stock creates an audit movement.'
    Add-Bullet 'Record payments against the correct order and confirm the synchronized order status.'
    Add-Bullet 'Review daily, weekly, monthly, product, customer, stock, order, and payment reports; export CSV when required.'
    Add-Bullet 'Maintain currency, contact details, low-stock threshold, shop logo, and invoice footer in Settings.'
    Add-Bullet 'Review inventory movement notes and investigate unexplained manual changes.'
    Add-Bullet 'Protect administrator credentials and establish a controlled user onboarding/offboarding procedure outside the current UI.'
    Add-Bullet 'Back up the database and uploaded storage together, and verify restoration.'

    Add-PageBreak
    Add-Heading 'Appendix F - Sample Login Credentials' 1
    Add-Table 'Seeded demonstration credentials' @('Role','Email','Password','Access') @(
        @('Administrator','admin@rasi.com','password','All modules'),
        @('Staff','staff@rasi.com','password','Dashboard, product view, customers, orders, POS and inventory')
    ) 10
    Add-Paragraph 'Security warning: these are demonstration credentials visible in the repository and login page. They must never be retained in a production deployment.' 'Normal' $wdAlignJustify $true

    Add-PageBreak
    Add-Heading 'Appendix G - Project Screenshot Register' 1
    Add-Table 'Captured screenshot register' @('Asset','Verified page','Report location') @(
        @('01-login.png','Login','Chapter 7.1'),
        @('02-dashboard.png','Dashboard','Chapter 7.2'),
        @('03-products.png','Products','Chapter 7.4'),
        @('04-categories.png','Categories','Chapter 7.3'),
        @('05-customers.png','Customers','Chapter 7.5'),
        @('06-orders.png','Orders','Chapter 7.6'),
        @('07-inventory.png','Inventory','Chapter 7.7'),
        @('08-reports.png','Reports','Chapter 7.11'),
        @('09-pos.png','POS','Chapter 7.9'),
        @('10-invoice.png','Invoice','Chapter 7.10'),
        @('11-settings.png','Settings','Chapter 7.13'),
        @('12-suppliers.png','Suppliers','Chapter 7.8'),
        @('13-purchases.png','Purchases','Chapter 7.8'),
        @('14-payments.png','Payments','Chapter 7.12'),
        @('15-database.png','phpMyAdmin database structure','Chapter 5')
    ) 9

    Add-PageBreak
    Add-Heading 'Appendix H - Database SQL' 1
    Add-BodyBlock @'
The complete MySQL export is supplied with the project as erp_0972.sql. It contains CREATE TABLE statements, sample INSERT statements, primary keys, secondary indexes, auto-increment settings, and foreign-key constraints for all 11 business tables.

Artifact verification: size 20,881 bytes; SHA-256 63A49E9C7DB52DD82A79649D6C1A864BD7FA3260086F3E6174446654F42621B5. The filename in the current project is erp_0972.sql; README references to database.sql should be corrected to avoid deployment confusion.
'@
    Add-Table 'SQL referential actions' @('Child reference','Parent','Delete behavior') @(
        @('products.category_id','categories.id','SET NULL'),
        @('orders.customer_id','customers.id','RESTRICT'),
        @('orders.created_by','users.id','SET NULL'),
        @('order_items.order_id','orders.id','CASCADE'),
        @('order_items.product_id','products.id','RESTRICT'),
        @('purchase_items.supplier_id','suppliers.id','RESTRICT'),
        @('purchase_items.product_id','products.id','RESTRICT'),
        @('purchase_items.created_by','users.id','SET NULL'),
        @('payments.order_id','orders.id','CASCADE'),
        @('payments.customer_id','customers.id','SET NULL'),
        @('payments.created_by','users.id','SET NULL'),
        @('inventory_logs.product_id','products.id','CASCADE'),
        @('inventory_logs.created_by','users.id','SET NULL')
    ) 9

    Add-PageBreak
    Add-Heading 'Appendix I - Deployment Guide' 1
    Add-Paragraph '1. Provision a supported PHP/MySQL web host and a dedicated least-privilege database account.'
    Add-Paragraph '2. Deploy source with Composer production dependencies and optimize the autoloader.'
    Add-Paragraph '3. Set APP_ENV=production, APP_DEBUG=false, the canonical HTTPS APP_URL, a protected APP_KEY, secure cookies, and appropriate log rotation.'
    Add-Paragraph '4. Choose SQL-import or migration deployment, verify all constraints, and establish migration tracking.'
    Add-Paragraph '5. Link public storage, set permissions narrowly, and restrict executable uploads.'
    Add-Paragraph '6. Configure the web server document root to public, HTTPS, compression, cache headers, maximum upload size, and request logging.'
    Add-Paragraph '7. Replace demo credentials, disable public registration until an approval workflow exists, and add login throttling.'
    Add-Paragraph '8. Self-host or integrity-pin external assets and test operation under CDN failure.'
    Add-Paragraph '9. Execute the expanded regression, browser, security, backup-restore, and performance test plans.'
    Add-Paragraph '10. Obtain named user-acceptance sign-off and a rollback plan before processing live transactions.'

    Add-PageBreak
    Add-Heading 'Appendix J - Backup and Restore Guide' 1
    Add-Heading 'J.1 Database Backup' 2
    Add-Paragraph 'Use a protected command environment to run mysqldump with single-transaction and routines/triggers options appropriate to the server. Do not place database passwords in shared scripts or shell history. Store the resulting erp_0972 timestamped SQL file encrypted and off-host.'
    Add-Heading 'J.2 File Backup' 2
    Add-Paragraph 'Back up storage/app/public together with the database so product images and the shop logo remain consistent with stored paths. Also retain .env securely outside public web access, but never distribute APP_KEY or credentials inside the academic report.'
    Add-Heading 'J.3 Restore' 2
    Add-Paragraph 'Provision an empty database, import the verified SQL backup, restore public storage, configure .env, clear Laravel caches, and run application smoke tests. Confirm table counts, foreign keys, login, catalogue images, order totals, inventory balances, latest logs, reports, invoice, and receipt.'
    Add-Heading 'J.4 Verification Policy' 2
    Add-Paragraph 'A backup is not complete until a separate restore test succeeds. Record backup timestamp, checksum, database version, application revision, operator, restore result, and retention/disposal date.'

    Add-PageBreak
    Add-Heading 'Appendix K - Project Timeline and Gantt Chart' 1
    Add-BodyBlock @'
No dated project schedule or source-control history exists in the supplied workspace. The following is a non-historical work-package baseline for reproducing and completing the project. It must not be read as a claim about when the original developer performed the work.
'@
    Add-Table 'Reconstructed 12-week work-package Gantt chart (non-historical)' @('Work package','W1','W2','W3','W4','W5','W6','W7','W8','W9','W10','W11','W12') @(
        @('Requirements and scope','X','X','','','','','','','','','',''),
        @('Architecture and database','','X','X','','','','','','','','',''),
        @('Authentication and roles','','','X','X','','','','','','','',''),
        @('Products/categories/customers','','','X','X','X','','','','','','',''),
        @('Orders and stock service','','','','X','X','X','','','','','',''),
        @('Suppliers/purchases/payments','','','','','X','X','','','','','',''),
        @('POS, invoice and receipt','','','','','','X','X','','','','',''),
        @('Dashboard and reports','','','','','','','X','X','','','',''),
        @('Responsive UI and themes','','','','','','','X','X','X','','',''),
        @('Testing and defect correction','','','','','','','','X','X','X','',''),
        @('Security and deployment','','','','','','','','','X','X','X',''),
        @('Documentation and UAT','','','','','','','','','','X','X','X')
    ) 7.5

    Add-PageBreak
    Add-Heading 'Appendix L - Acceptance and Traceability Notes' 1
    Add-BodyBlock @'
Technical verification demonstrates that the application starts, authenticates, renders core modules, enforces observed role boundaries, reads/writes the configured database, generates report CSV and invoice HTML, and passes the included automated tests. Formal business acceptance remains outstanding.

Before sign-off, Rasi Fashion World should confirm product and customer fields, price authority, tax treatment, receipt/invoice compliance, stock reservation timing, cancellation/return process, payment reconciliation, supplier workflow, report definitions, low-stock policy, user onboarding, backup retention, and the priority defects listed in Chapter 13.
'@
    Add-Table 'Implementation-to-evidence traceability summary' @('Area','Source evidence','Runtime evidence','Acceptance state') @(
        @('Authentication/roles','AuthController, EnsureRole, route groups','Login capture, 403 role checks, feature tests','Technically verified; production controls pending'),
        @('Catalogue/customers','Controllers, models, Blade views','Products/categories/customers captures','Technically verified'),
        @('Orders/inventory','OrderService, InventoryService, schema','Orders/inventory captures and seeded movements','Technically verified; business approval pending'),
        @('POS','PosController and POS Blade','POS capture and seeded sale','Partial; barcode and tax defects open'),
        @('Payments/reports','Controllers and query builders','Payment/report captures, CSV HTTP 200','Technically verified; metric definitions pending'),
        @('Invoice/receipt','Standalone Blade views','Invoice capture and download HTTP 200','Technically verified; fiscal compliance not assessed'),
        @('Settings/theme','SettingController, Erp helper, CSS variables','Settings capture','Partial; theme accent ineffective'),
        @('Database/deployment','Migration, SQL dump, config','phpMyAdmin capture and table counts','Operational; migration ledger pending')
    ) 8.5

    # Apply A4 setup to all sections and page numbering.
    foreach ($section in $doc.Sections) {
        $section.PageSetup.PageWidth = $word.CentimetersToPoints(21)
        $section.PageSetup.PageHeight = $word.CentimetersToPoints(29.7)
        $section.PageSetup.TopMargin = $word.InchesToPoints(1)
        $section.PageSetup.BottomMargin = $word.InchesToPoints(1)
        $section.PageSetup.LeftMargin = $word.InchesToPoints(1)
        $section.PageSetup.RightMargin = $word.InchesToPoints(1)
        foreach ($header in $section.Headers) { $header.Range.Text = '' }
    }

    if ($doc.Sections.Count -ge 1) {
        foreach ($footer in $doc.Sections.Item(1).Footers) { $footer.Range.Text = '' }
    }
    if ($doc.Sections.Count -ge 2) {
        $sec = $doc.Sections.Item(2)
        $footer = $sec.Footers.Item(1)
        $footer.LinkToPrevious = $false
        $footer.Range.Text = ''
        $footer.Range.ParagraphFormat.Alignment = $wdAlignCenter
        $footer.Range.Font.Name = 'Times New Roman'
        $footer.Range.Font.Size = 10
        $footer.Range.Font.Color = $black
        $footer.PageNumbers.NumberStyle = $wdPageNumberStyleLowercaseRoman
        $footer.PageNumbers.RestartNumberingAtSection = $true
        $footer.PageNumbers.StartingNumber = 1
        $null = $footer.PageNumbers.Add()
    }
    if ($doc.Sections.Count -ge 3) {
        $sec = $doc.Sections.Item(3)
        $footer = $sec.Footers.Item(1)
        $footer.LinkToPrevious = $false
        $footer.Range.Text = ''
        $footer.Range.ParagraphFormat.Alignment = $wdAlignCenter
        $footer.Range.Font.Name = 'Times New Roman'
        $footer.Range.Font.Size = 10
        $footer.Range.Font.Color = $black
        $footer.PageNumbers.NumberStyle = $wdPageNumberStyleArabic
        $footer.PageNumbers.RestartNumberingAtSection = $true
        $footer.PageNumbers.StartingNumber = 1
        $null = $footer.PageNumbers.Add()
    }

    $doc.Repaginate()
    foreach ($toc in $doc.TablesOfContents) { $toc.Update() }
    $doc.Fields.Update() | Out-Null
    $doc.Repaginate()

    if (Test-Path -LiteralPath $OutputPath) { Remove-Item -LiteralPath $OutputPath -Force }
    $doc.SaveAs2($OutputPath, $wdFormatDocumentDefault)

    New-Item -ItemType Directory -Force -Path (Split-Path $PreviewPath -Parent) | Out-Null
    if (Test-Path -LiteralPath $PreviewPath) { Remove-Item -LiteralPath $PreviewPath -Force }
    $doc.ExportAsFixedFormat($PreviewPath, $wdFormatPDF)

    $pages = $doc.ComputeStatistics(2)
    $words = $doc.ComputeStatistics(0)
    $tables = $doc.Tables.Count
    $figures = $doc.InlineShapes.Count
    Write-Output ('DOCX=' + $OutputPath)
    Write-Output ('PDF_PREVIEW=' + $PreviewPath)
    Write-Output ('PAGES=' + $pages)
    Write-Output ('WORDS=' + $words)
    Write-Output ('TABLES=' + $tables)
    Write-Output ('INLINE_FIGURES=' + $figures)
}
finally {
    if ($doc -ne $null) {
        try { $doc.Close($false) } catch { }
        [void][Runtime.InteropServices.Marshal]::ReleaseComObject($doc)
    }
    if ($word -ne $null) {
        try { $word.Quit() } catch { }
        [void][Runtime.InteropServices.Marshal]::ReleaseComObject($word)
    }
    [GC]::Collect()
    [GC]::WaitForPendingFinalizers()
}
