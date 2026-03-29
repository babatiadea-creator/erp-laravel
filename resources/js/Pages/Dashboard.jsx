import React, { useState, useEffect } from "react";
import axios from "axios";
import SummaryCard from "../Components/Dashboard/SummaryCard";
import DailyCostChart from "../Components/Dashboard/DailyCostChart";
import MaterialUsageChart from "../Components/Dashboard/MaterialUsageChart";
import DailyReportApproval from "../Components/DailyReport/DailyReportApproval";

const Dashboard = () => {
    const [dashboardData, setDashboardData] = useState(null);
    const [dailyCosts, setDailyCosts] = useState([]);
    const [topMaterials, setTopMaterials] = useState([]);
    const [loading, setLoading] = useState(true);
    const [error, setError] = useState(null);

    useEffect(() => {
        fetchDashboardData();
    }, []);

    const fetchDashboardData = async () => {
        try {
            setLoading(true);
            setError(null);

            // Fetch dashboard data from the advanced API endpoint
            const response = await axios.get("/api/dashboard/advanced/1");

            if (response.data.success) {
                setDashboardData(response.data.data);
                setDailyCosts(response.data.data.daily_costs || []);
                setTopMaterials(response.data.data.top_materials || []);
            }
        } catch (err) {
            console.error("Error fetching dashboard data:", err);
            setError("Failed to load dashboard data. Please try again.");
        } finally {
            setLoading(false);
        }
    };

    const formatCurrency = (value) => {
        return `Rp ${(value || 0).toLocaleString("id-ID")}`;
    };

    if (loading) {
        return (
            <div className="min-h-screen bg-gray-100 p-6">
                <div className="max-w-7xl mx-auto">
                    <div className="animate-pulse">
                        <div className="h-8 bg-gray-300 rounded w-1/4 mb-6"></div>
                        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-8">
                            {[1, 2, 3, 4].map((i) => (
                                <div
                                    key={i}
                                    className="h-32 bg-gray-300 rounded-lg"
                                ></div>
                            ))}
                        </div>
                        <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
                            <div className="h-80 bg-gray-300 rounded-lg"></div>
                            <div className="h-80 bg-gray-300 rounded-lg"></div>
                        </div>
                    </div>
                </div>
            </div>
        );
    }

    if (error) {
        return (
            <div className="min-h-screen bg-gray-100 p-6">
                <div className="max-w-7xl mx-auto">
                    <div className="bg-red-50 border border-red-200 rounded-lg p-6 text-center">
                        <p className="text-red-600 mb-4">{error}</p>
                        <button
                            onClick={fetchDashboardData}
                            className="bg-red-600 text-white px-4 py-2 rounded hover:bg-red-700 transition-colors"
                        >
                            Retry
                        </button>
                    </div>
                </div>
            </div>
        );
    }

    return (
        <div className="min-h-screen bg-gray-100 p-6">
            <div className="max-w-7xl mx-auto">
                {/* Header */}
                <div className="mb-8">
                    <h1 className="text-3xl font-bold text-gray-900">
                        Dashboard
                    </h1>
                    <p className="text-gray-600 mt-2">
                        Project cost and material usage overview
                    </p>
                </div>

                {/* Summary Card */}
                <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6 mb-8">
                    <SummaryCard
                        title="Total Cost"
                        value={formatCurrency(dashboardData?.total_cost)}
                        subtitle="Overall project cost"
                    />
                    <SummaryCard
                        title="Daily Reports"
                        value={dailyCosts.length}
                        subtitle="Days with activity"
                    />
                    <SummaryCard
                        title="Materials Tracked"
                        value={topMaterials.length}
                        subtitle="Top materials used"
                    />
                </div>

                {/* Charts */}
                <div className="grid grid-cols-1 lg:grid-cols-2 gap-6 mb-8">
                    <DailyCostChart
                        data={dailyCosts}
                        title="Daily Costs (Last 30 Days)"
                    />
                    <MaterialUsageChart
                        data={topMaterials}
                        title="Top 5 Materials Usage"
                    />
                </div>

                {/* Top Materials List */}
                <div className="bg-white rounded-lg shadow-md p-6 border border-gray-200 mb-8">
                    <h3 className="text-lg font-semibold text-gray-900 mb-4">
                        Top Materials by Quantity
                    </h3>
                    {topMaterials.length > 0 ? (
                        <div className="space-y-4">
                            {topMaterials.slice(0, 5).map((material, index) => (
                                <div
                                    key={index}
                                    className="flex justify-between items-center p-3 bg-gray-50 rounded-lg"
                                >
                                    <div>
                                        <p className="font-medium text-gray-900">
                                            {material.material_name}
                                        </p>
                                    </div>
                                    <div className="text-right">
                                        <p className="font-semibold text-gray-900">
                                            {material.total_qty?.toLocaleString(
                                                "id-ID",
                                            )}
                                        </p>
                                    </div>
                                </div>
                            ))}
                        </div>
                    ) : (
                        <p className="text-gray-500 text-center py-4">
                            No materials data available
                        </p>
                    )}
                </div>

                {/* Daily Report Approval */}
                <DailyReportApproval />
            </div>
        </div>
    );
};

export default Dashboard;
