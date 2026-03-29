<!DOCTYPE html>
<html lang="id">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Laporan Harian - {{ $dailyReport->project->name }}</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Arial', sans-serif;
            font-size: 11px;
            line-height: 1.4;
            color: #333;
        }

        .header {
            text-align: center;
            margin-bottom: 20px;
            border-bottom: 2px solid #333;
            padding-bottom: 10px;
        }

        .header h1 {
            font-size: 18px;
            margin-bottom: 5px;
        }

        .header h2 {
            font-size: 14px;
            font-weight: normal;
            color: #666;
        }

        .info-section {
            margin-bottom: 20px;
        }

        .info-section h3 {
            background-color: #f5f5f5;
            padding: 8px;
            margin-bottom: 10px;
            font-size: 13px;
            border-left: 4px solid #007bff;
        }

        .info-grid {
            display: table;
            width: 100%;
            margin-bottom: 10px;
        }

        .info-row {
            display: table-row;
        }

        .info-cell {
            display: table-cell;
            padding: 4px 8px;
            border: 1px solid #ddd;
            width: 50%;
        }

        .info-label {
            font-weight: bold;
            background-color: #f9f9f9;
            width: 30%;
        }

        .info-value {
            width: 70%;
        }

        table {
            width: 100%;
            border-collapse: collapse;
            margin-bottom: 20px;
            font-size: 10px;
        }

        th,
        td {
            border: 1px solid #ddd;
            padding: 6px 8px;
            text-align: left;
        }

        th {
            background-color: #007bff;
            color: white;
            font-weight: bold;
            text-align: center;
        }

        td {
            vertical-align: top;
        }

        .text-right {
            text-align: right;
        }

        .text-center {
            text-align: center;
        }

        .total-row {
            font-weight: bold;
            background-color: #f5f5f5;
        }

        .summary-box {
            border: 2px solid #007bff;
            padding: 15px;
            margin: 20px 0;
            background-color: #f8f9fa;
        }

        .summary-title {
            font-weight: bold;
            font-size: 14px;
            margin-bottom: 10px;
            color: #007bff;
        }

        .summary-item {
            margin: 5px 0;
        }

        .footer {
            margin-top: 30px;
            border-top: 1px solid #ddd;
            padding-top: 10px;
            font-size: 9px;
            color: #666;
        }

        .signature-section {
            display: table;
            width: 100%;
            margin-top: 30px;
        }

        .signature-box {
            display: table-cell;
            width: 50%;
            text-align: center;
            padding: 10px;
        }

        .signature-line {
            border-top: 1px solid #333;
            margin-top: 60px;
            padding-top: 5px;
        }

        .page-break {
            page-break-after: always;
        }

        .no-data {
            text-align: center;
            color: #999;
            font-style: italic;
            padding: 20px;
        }

        .status-badge {
            display: inline-block;
            padding: 2px 8px;
            border-radius: 3px;
            font-size: 9px;
            font-weight: bold;
            text-transform: uppercase;
        }

        .status-draft {
            background-color: #6c757d;
            color: white;
        }

        .status-submitted {
            background-color: #ffc107;
            color: black;
        }

        .status-approved {
            background-color: #28a745;
            color: white;
        }

        .status-rejected {
            background-color: #dc3545;
            color: white;
        }

        @media print {
            body {
                -webkit-print-color-adjust: exact;
            }
        }
    </style>
</head>

<body>
    <div class="header">
        <h1>LAPORAN HARIAN PROYEK</h1>
        <h2>{{ $dailyReport->project->name ?? 'Nama Proyek Tidak Tersedia' }}</h2>
    </div>

    <div class="info-section">
        <h3>Informasi Umum</h3>
        <div class="info-grid">
            <div class="info-row">
                <div class="info-cell info-label">Tanggal Laporan</div>
                <div class="info-cell info-value">{{ $dailyReport->date->format('d F Y') }}</div>
            </div>
            <div class="info-row">
                <div class="info-cell info-label">Status</div>
                <div class="info-cell info-value">
                    <span class="status-badge status-{{ $dailyReport->status }}">
                        {{ ucfirst($dailyReport->status) }}
                    </span>
                </div>
            </div>
            <div class="info-row">
                <div class="info-cell info-label">Cuaca</div>
                <div class="info-cell info-value">{{ $dailyReport->weather ?? '-' }}</div>
            </div>
            <div class="info-row">
                <div class="info-cell info-label">Jumlah Pekerja</div>
                <div class="info-cell info-value">{{ $dailyReport->worker_count ?? '-' }} orang</div>
            </div>
        </div>
    </div>

    <div class="info-section">
        <h3>Material yang Digunakan</h3>
        @if ($dailyReport->materialUsages->count() > 0)
            <table>
                <thead>
                    <tr>
                        <th>No</th>
                        <th>Nama Material</th>
                        <th>Satuan</th>
                        <th>Item RAP</th>
                        <th>Qty</th>
                        <th>Harga Satuan (Rp)</th>
                        <th>Total Biaya (Rp)</th>
                    </tr>
                </thead>
                <tbody>
                    @php $totalMaterialCost = 0; @endphp
                    @foreach ($dailyReport->materialUsages as $index => $materialUsage)
                        @php
                            $unitPrice = $materialUsage->qty > 0 ? $materialUsage->total_cost / $materialUsage->qty : 0;
                            $totalMaterialCost += $materialUsage->total_cost;
                        @endphp
                        <tr>
                            <td class="text-center">{{ $index + 1 }}</td>
                            <td>{{ $materialUsage->material->name ?? '-' }}</td>
                            <td>{{ $materialUsage->material->unit ?? '-' }}</td>
                            <td>{{ $materialUsage->rapItem->description ?? '-' }}</td>
                            <td class="text-right">{{ number_format($materialUsage->qty, 2, ',', '.') }}</td>
                            <td class="text-right">{{ number_format($unitPrice, 2, ',', '.') }}</td>
                            <td class="text-right">{{ number_format($materialUsage->total_cost, 2, ',', '.') }}</td>
                        </tr>
                    @endforeach
                    <tr class="total-row">
                        <td colspan="6" class="text-right"><strong>TOTAL BIAYA MATERIAL:</strong></td>
                        <td class="text-right"><strong>Rp {{ number_format($totalMaterialCost, 2, ',', '.') }}</strong>
                        </td>
                    </tr>
                </tbody>
            </table>
        @else
            <div class="no-data">Tidak ada material yang digunakan pada laporan ini</div>
        @endif
    </div>

    @if ($dailyReport->equipmentUsages->count() > 0)
        <div class="info-section">
            <h3>Peralatan yang Digunakan</h3>
            <table>
                <thead>
                    <tr>
                        <th>No</th>
                        <th>Nama Peralatan</th>
                        <th>Durasi Penggunaan</th>
                        <th>Keterangan</th>
                    </tr>
                </thead>
                <tbody>
                    @foreach ($dailyReport->equipmentUsages as $index => $equipmentUsage)
                        <tr>
                            <td class="text-center">{{ $index + 1 }}</td>
                            <td>{{ $equipmentUsage->equipment_name ?? 'Peralatan #' . $equipmentUsage->equipment_id }}
                            </td>
                            <td class="text-right">{{ number_format($equipmentUsage->total_hours ?? 0, 2, ',', '.') }}
                                jam</td>
                            <td>{{ $equipmentUsage->notes ?? '-' }}</td>
                        </tr>
                    @endforeach
                </tbody>
            </table>
        </div>
    @endif

    <div class="summary-box">
        <div class="summary-title">Ringkasan Laporan</div>
        <div class="summary-item"><strong>Total Material:</strong> {{ $dailyReport->materialUsages->count() }} item
        </div>
        <div class="summary-item"><strong>Total Biaya Material:</strong> Rp
            {{ number_format($totalMaterialCost ?? 0, 2, ',', '.') }}</div>
        @if ($dailyReport->equipmentUsages->count() > 0)
            <div class="summary-item"><strong>Total Peralatan:</strong> {{ $dailyReport->equipmentUsages->count() }}
                unit</div>
        @endif
        <div class="summary-item"><strong>Jumlah Pekerja:</strong> {{ $dailyReport->worker_count ?? 0 }} orang</div>
    </div>

    <div class="footer">
        <div class="signature-section">
            <div class="signature-box">
                <div>Dibuat oleh,</div>
                <div class="signature-line">
                    <strong>{{ $generatedBy }}</strong><br>
                    {{ $generatedAt }}
                </div>
            </div>
            <div class="signature-box">
                <div>Disetujui oleh,</div>
                <div class="signature-line">
                    <strong>_________________</strong><br>
                    Tanggal: ___________
                </div>
            </div>
        </div>

        <div style="margin-top: 20px; text-align: center;">
            <small>Laporan ini digenerate secara otomatis oleh Sistem ERP pada {{ $generatedAt }}</small>
        </div>
    </div>
</body>

</html>
