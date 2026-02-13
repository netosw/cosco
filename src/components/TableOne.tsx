import { Link } from 'react-router-dom';
import { supabase } from '../lib/supabase';
import { useEffect, useState } from 'react';

type RecentSale = {
    id: string;
    sale_price: number;
    sale_date: string;
    items: { name: string };
};

const TableOne = () => {
    const [sales, setSales] = useState<RecentSale[]>([]);

    useEffect(() => {
        fetchRecentSales();
    }, []);

    async function fetchRecentSales() {
        const { data } = await supabase
            .from('sales')
            .select('*, items(name)')
            .order('sale_date', { ascending: false })
            .limit(5);

        if (data) setSales(data);
    }

    return (
        <div className="rounded-sm border border-stroke bg-white px-5 pt-6 pb-2.5 shadow-sm sm:px-7.5 xl:pb-1">
            <h4 className="mb-6 text-xl font-semibold text-black">
                Recent Sales
            </h4>

            <div className="flex flex-col">
                <div className="grid grid-cols-3 rounded-sm bg-gray-2 dark:bg-meta-4 sm:grid-cols-4">
                    <div className="p-2.5 xl:p-5">
                        <h5 className="text-sm font-medium uppercase xsm:text-base">
                            Item
                        </h5>
                    </div>
                    <div className="p-2.5 xl:p-5 text-center">
                        <h5 className="text-sm font-medium uppercase xsm:text-base">
                            Price
                        </h5>
                    </div>
                    <div className="hidden p-2.5 xl:p-5 text-center sm:block">
                        <h5 className="text-sm font-medium uppercase xsm:text-base">
                            Date
                        </h5>
                    </div>
                    <div className="p-2.5 xl:p-5 text-center">
                        <h5 className="text-sm font-medium uppercase xsm:text-base">
                            Status
                        </h5>
                    </div>
                </div>

                {sales.map((sale) => (
                    <div
                        className={`grid grid-cols-3 sm:grid-cols-4 ${'border-b border-stroke dark:border-strokedark'
                            }`}
                        key={sale.id}
                    >
                        <div className="flex items-center gap-3 p-2.5 xl:p-5">
                            <p className="hidden text-black dark:text-white sm:block">
                                {sale.items?.name}
                            </p>
                        </div>

                        <div className="flex items-center justify-center p-2.5 xl:p-5">
                            <p className="text-black dark:text-white">${sale.sale_price.toFixed(2)}</p>
                        </div>

                        <div className="hidden items-center justify-center p-2.5 xl:p-5 sm:flex">
                            <p className="text-meta-5">{new Date(sale.sale_date).toLocaleDateString()}</p>
                        </div>

                        <div className="flex items-center justify-center p-2.5 xl:p-5">
                            <p className="text-success">Paid</p>
                        </div>
                    </div>
                ))}
            </div>

            <div className="py-4 text-center">
                <Link to="/sales" className="text-sm font-medium text-primary hover:underline">View All Sales</Link>
            </div>
        </div>
    );
};

export default TableOne;
