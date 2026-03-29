<?php

namespace App\Http\Controllers;

use App\Models\Project;
use Illuminate\Http\JsonResponse;

class ProjectController extends Controller
{
    /**
     * Get all projects
     */
    public function index(): JsonResponse
    {
        $projects = Project::all();

        return response()->json([
            'success' => true,
            'data' => $projects,
        ]);
    }
}
