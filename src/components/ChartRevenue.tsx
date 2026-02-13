import { type ApexOptions } from 'apexcharts';
import React, { useState } from 'react';
import ReactApexChart from 'react-apexcharts';

const options: ApexOptions = {
    colors: ['#3C50E0', '#80CAEE'],
    chart: {
        fontFamily: 'Satoshi, sans-serif',
        type: 'bar',
        height: 335,
        stacked: false,
        toolbar: {
            show: false,
        },
        zoom: {
            enabled: false,
        },
    },
    responsive: [
        {
            breakpoint: 1536,
            options: {
                plotOptions: {
                    bar: {
                        borderRadius: 3,
                        columnWidth: '25%',
                    },
                },
            },
        },
    ],
    plotOptions: {
        bar: {
            horizontal: false,
            borderRadius: 3,
            columnWidth: '25%',
            borderRadiusApplication: 'end',
            borderRadiusWhenStacked: 'last',
        },
    },
    dataLabels: {
        enabled: false,
    },
    xaxis: {
        categories: ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'],
        axisBorder: { show: false },
        axisTicks: { show: false },
        labels: { style: { colors: '#64748B' } }
    },
    yaxis: {
        labels: { style: { colors: '#64748B' } }
    },
    grid: {
        strokeDashArray: 4,
        yaxis: {
            lines: { show: true }
        }
    },
    legend: {
        show: false,
    },
    fill: {
        opacity: 1,
    },
};

interface ChartRevenueProps { }

const ChartRevenue: React.FC<ChartRevenueProps> = () => {
    const [state] = useState({
        series: [
            {
                name: 'Sales',
                data: [160, 380, 190, 290, 180, 190, 280, 100, 210, 380, 270, 110], // Mock data mimicking the peaks in screenshot
            }
        ],
    });

    return (
        <div className="col-span-12 rounded-sm border border-stroke bg-white p-7.5 shadow-sm xl:col-span-8">
            <div className="mb-4 justify-between gap-4 sm:flex">
                <div>
                    <h4 className="text-xl font-semibold text-black">
                        Monthly Sales
                    </h4>
                </div>
            </div>

            <div>
                <div id="chartOne" className="-ml-5 h-[355px] w-[105%]">
                    <ReactApexChart
                        options={options}
                        series={state.series}
                        type="bar"
                        height={350}
                    />
                </div>
            </div>
        </div>
    );
};

export default ChartRevenue;
