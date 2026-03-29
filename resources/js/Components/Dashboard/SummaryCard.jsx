import React from "react";

const SummaryCard = ({ title, value, subtitle, trend, trendValue }) => {
    return (
        <div className="bg-white rounded-lg shadow-md p-6 border border-gray-200">
            <div className="flex justify-between items-start">
                <div>
                    <h3 className="text-sm font-medium text-gray-500 uppercase tracking-wider">
                        {title}
                    </h3>
                    <p className="mt-2 text-3xl font-bold text-gray-900">
                        {value}
                    </p>
                    {subtitle && (
                        <p className="mt-1 text-sm text-gray-600">{subtitle}</p>
                    )}
                </div>
                {trend && (
                    <div
                        className={`flex items-center px-2.5 py-0.5 rounded-full text-sm font-medium ${
                            trend === "up"
                                ? "bg-green-100 text-green-800"
                                : "bg-red-100 text-red-800"
                        }`}
                    >
                        {trend === "up" ? "↑" : "↓"} {trendValue}
                    </div>
                )}
            </div>
        </div>
    );
};

export default SummaryCard;
