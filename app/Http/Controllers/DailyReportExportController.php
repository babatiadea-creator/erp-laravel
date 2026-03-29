<?php

namespace App\Http\Controllers;

use App\Models\DailyReport;
use Barryvdh\DomPDF\Facade\Pdf;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Exception;

class DailyReportExportController extends Controller
{
    /**
     * Export Daily Report to PDF
     *
     * @param int $id
     * @param Request $request
     * @return Response
     */
    public function exportPdf(int $id, Request $request): Response
    {
        try {
            $dailyReport = DailyReport::with([
                'project',
                'materialUsages.material',
                'materialUsages.rapItem',
                'equipmentUsages',
                'photos'
            ])->findOrFail($id);

            $data = [
                'dailyReport' => $dailyReport,
                'generatedAt' => now()->format('d/m/Y H:i:s'),
                'generatedBy' => auth()->user()->name ?? 'System',
            ];

            $pdf = Pdf::loadView('exports.daily-report-pdf', $data);

            // Set paper size and orientation
            $pdf->setPaper('A4', 'portrait');

            // Optional: Set options for better rendering
            $pdf->setOptions([
                'isHtml5ParserEnabled' => true,
                'isRemoteEnabled' => true,
            ]);

            $filename = "daily-report-{$dailyReport->project->name}-{$dailyReport->date->format('Y-m-d')}.pdf";

            return $pdf->download($filename);
        } catch (Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Gagal mengexport PDF: ' . $e->getMessage(),
            ], 500);
        }
    }

    /**
     * Preview Daily Report PDF in browser
     *
     * @param int $id
     * @param Request $request
     * @return Response
     */
    public function previewPdf(int $id, Request $request): Response
    {
        try {
            $dailyReport = DailyReport::with([
                'project',
                'materialUsages.material',
                'materialUsages.rapItem',
                'equipmentUsages',
                'photos'
            ])->findOrFail($id);

            $data = [
                'dailyReport' => $dailyReport,
                'generatedAt' => now()->format('d/m/Y H:i:s'),
                'generatedBy' => auth()->user()->name ?? 'System',
            ];

            $pdf = Pdf::loadView('exports.daily-report-pdf', $data);

            $pdf->setPaper('A4', 'portrait');
            $pdf->setOptions([
                'isHtml5ParserEnabled' => true,
                'isRemoteEnabled' => true,
            ]);

            return $pdf->stream();
        } catch (Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Gagal menampilkan PDF: ' . $e->getMessage(),
            ], 500);
        }
    }
}
