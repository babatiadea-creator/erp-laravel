<?php

namespace App\Http\Controllers;

use App\Http\Requests\StoreDailyReportPhotoRequest;
use App\Models\DailyReport;
use App\Models\DailyReportPhoto;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\Storage;

class DailyReportPhotoController extends Controller
{
    /**
     * Upload photo for a daily report.
     *
     * @param StoreDailyReportPhotoRequest $request
     * @param int $id Daily Report ID
     * @return JsonResponse
     */
    public function store(StoreDailyReportPhotoRequest $request, int $id): JsonResponse
    {
        // Check if daily report exists
        $dailyReport = DailyReport::findOrFail($id);

        // Store the uploaded file
        $filePath = $request->file('photo')->store(
            'daily_reports/' . $id,
            'public'
        );

        // Create photo record in database
        $photo = DailyReportPhoto::create([
            'daily_report_id' => $dailyReport->id,
            'type' => $request->input('type'),
            'file_path' => $filePath,
        ]);

        return response()->json([
            'success' => true,
            'data' => [
                'id' => $photo->id,
                'daily_report_id' => $photo->daily_report_id,
                'type' => $photo->type,
                'file_path' => $photo->file_path,
                'url' => $photo->url,
                'created_at' => $photo->created_at,
            ],
        ], 201);
    }
}
