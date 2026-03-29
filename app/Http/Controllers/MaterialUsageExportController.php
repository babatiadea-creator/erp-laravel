<?php

namespace App\Http\Controllers;

use App\Models\DailyMaterialUsage;
use Maatwebsite\Excel\Facades\Excel;
use App\Exports\MaterialUsageExport;
use App\Exports\SimpleMaterialUsageExport;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Exception;

class MaterialUsageExportController extends Controller
{
    /**
     * Export Material Usage by Daily Report to Excel
     *
     * @param int $dailyReportId
     * @param Request $request
     * @return Response
     */
    public function exportByDailyReport(int $dailyReportId, Request $request)
    {
        try {
            $filters = [
                'daily_report_id' => $dailyReportId
            ];

            $filename = "material-usage-daily-report-{$dailyReportId}-" . now()->format('Y-m-d') . '.xlsx';

            return Excel::download(new MaterialUsageExport($filters), $filename);
        } catch (Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Gagal mengexport Excel: ' . $e->getMessage(),
            ], 500);
        }
    }

    /**
     * Export Simple Material Usage to Excel (3 kolom: Date, Material, Quantity)
     *
     * @param Request $request
     * @return Response
     */
    public function exportSimpleExcel(Request $request)
    {
        try {
            $filters = $request->only([
                'project_id',
                'material_id',
                'date_from',
                'date_to'
            ]);

            $filename = 'material-usage-report-' . now()->format('Y-m-d-H-i-s') . '.xlsx';

            return Excel::download(new SimpleMaterialUsageExport($filters), $filename);
        } catch (Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Gagal mengexport Excel: ' . $e->getMessage(),
            ], 500);
        }
    }

    /**
     * Export Material Usage to Excel (3 kolom: Date, Material, Quantity)
     * Method sesuai requirement: exportExcel()
     *
     * @param Request $request
     * @return Response
     */
    public function exportExcel(Request $request)
    {
        try {
            $filters = $request->only([
                'project_id',
                'material_id',
                'date_from',
                'date_to'
            ]);

            $filename = 'material-usage-' . now()->format('Y-m-d-H-i-s') . '.xlsx';

            return Excel::download(new SimpleMaterialUsageExport($filters), $filename);
        } catch (Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Gagal mengexport Excel: ' . $e->getMessage(),
            ], 500);
        }
    }
}
