@extends('layouts.app')

@section('title', 'Reports')

@section('content')
    <div class="page-head">
        <div>
            <h2>Business Reports</h2>
            <p>Analyze sales, products, customers, orders, and stock performance with professional reporting tools.</p>
        </div>
        <div class="toolbar">
            <button class="btn ghost" type="button" onclick="window.print()"><i class="ri-printer-line"></i> Print</button>
            <a class="btn gold" href="{{ route('reports.export', request()->query()) }}"><i class="ri-file-excel-2-line"></i> Export CSV</a>
        </div>
    </div>

    <div class="form-panel">
        <form class="filter-bar" method="GET">
            <select class="select" name="type">
                @foreach([
                    'daily_sales' => 'Daily Sales Report',
                    'weekly_sales' => 'Weekly Sales Report',
                    'monthly_sales' => 'Monthly Sales Report',
                    'products' => 'Product List Report',
                    'customers' => 'Customer List Report',
                    'stock' => 'Stock Availability Report',
                    'low_stock' => 'Low Stock Report',
                    'orders' => 'Order Report',
                    'payments' => 'Payment Report',
                ] as $value => $label)
                    <option value="{{ $value }}" @selected($type === $value)>{{ $label }}</option>
                @endforeach
            </select>
            <input class="input" type="date" name="start_date" value="{{ $start }}">
            <input class="input" type="date" name="end_date" value="{{ $end }}">
            <input class="input" name="search" value="{{ $search }}" placeholder="Search report">
            <button class="btn primary" type="submit"><i class="ri-filter-3-line"></i> Apply</button>
        </form>
    </div>

    <div class="grid grid-3" style="margin-top:18px;">
        @foreach($summary as $label => $value)
            <div class="stat-card">
                <i class="ri-bar-chart-grouped-line"></i>
                <span>{{ $label }}</span>
                <strong>{{ $value }}</strong>
            </div>
        @endforeach
    </div>

    <div class="chart-card" style="margin-top:18px;">
        <div class="chart-header">
            <div>
                <h3 class="section-title">Chart visualization</h3>
                <p class="chart-caption">Compact report overview</p>
            </div>
        </div>
        <div class="chart-wrapper">
            <canvas id="reportChart"></canvas>
        </div>
    </div>

    <div class="table-wrap" style="margin-top:18px;">
        <input class="input" data-table-search="#reportTable" placeholder="Quick filter visible rows" style="margin-bottom:12px;">
        <table class="data-table" id="reportTable">
            <thead>
            <tr>
                @foreach($columns as $column)
                    <th>{{ $column }}</th>
                @endforeach
            </tr>
            </thead>
            <tbody>
            @forelse($rows as $row)
                <tr>
                    @foreach($row as $cell)
                        <td>{{ $cell }}</td>
                    @endforeach
                </tr>
            @empty
                <tr><td colspan="{{ count($columns) }}">No report data found.</td></tr>
            @endforelse
            </tbody>
        </table>
    </div>
@endsection

@push('scripts')
    <script>
        window.RASI_REPORT_CHART = @json($chart);
    </script>
@endpush
