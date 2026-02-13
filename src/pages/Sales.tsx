import { useEffect, useState } from 'react';
import { supabase } from '../lib/supabase';

type Sale = {
    id: string;
    sale_price: number;
    commission_amt: number;
    payout_amt: number;
    sale_date: string;
    items: {
        name: string;
        supplier_id: string;
    }
};

export default function Sales() {
    const [sales, setSales] = useState<Sale[]>([]);
    const [loading, setLoading] = useState(true);

    useEffect(() => {
        fetchSales();
    }, []);

    async function fetchSales() {
        setLoading(true);
        const { data, error } = await supabase
            .from('sales')
            .select('*, items(name, supplier_id)')
            .order('sale_date', { ascending: false });

        if (error) {
            console.error('Error fetching sales:', error);
        } else {
            setSales(data || []);
        }
        setLoading(false);
    }

    return (
        <>
            <div className="mb-6 flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
                <h2 className="text-title-md2 font-semibold text-black dark:text-white">
                    Sales History
                </h2>
            </div>

            <div className="rounded-sm border border-stroke bg-white px-5 pt-6 pb-2.5 shadow-default dark:border-strokedark dark:bg-boxdark sm:px-7.5 xl:pb-1">
                <div className="max-w-full overflow-x-auto">
                    <table className="w-full table-auto">
                        <thead>
                            <tr className="bg-gray-2 text-left dark:bg-meta-4">
                                <th className="min-w-[150px] py-4 px-4 font-medium text-black dark:text-white xl:pl-11">Date</th>
                                <th className="min-w-[220px] py-4 px-4 font-medium text-black dark:text-white">Item</th>
                                <th className="py-4 px-4 font-medium text-black dark:text-white">Sale Price</th>
                                <th className="py-4 px-4 font-medium text-black dark:text-white">Commission</th>
                                <th className="py-4 px-4 font-medium text-black dark:text-white">Payout</th>
                            </tr>
                        </thead>
                        <tbody>
                            {loading ? (
                                <tr><td colSpan={5} className="py-5 text-center">Loading...</td></tr>
                            ) : sales.length === 0 ? (
                                <tr><td colSpan={5} className="py-5 text-center text-gray-500">No sales recorded.</td></tr>
                            ) : (
                                sales.map((sale) => (
                                    <tr key={sale.id}>
                                        <td className="border-b border-[#eee] py-5 px-4 pl-9 dark:border-strokedark xl:pl-11">
                                            <p className="text-black dark:text-white">{new Date(sale.sale_date).toLocaleDateString()}</p>
                                        </td>
                                        <td className="border-b border-[#eee] py-5 px-4 dark:border-strokedark">
                                            <h5 className="font-medium text-black dark:text-white">{sale.items?.name || 'Unknown Item'}</h5>
                                        </td>
                                        <td className="border-b border-[#eee] py-5 px-4 dark:border-strokedark">
                                            <p className="text-black dark:text-white">${sale.sale_price.toFixed(2)}</p>
                                        </td>
                                        <td className="border-b border-[#eee] py-5 px-4 dark:border-strokedark">
                                            <p className="text-success">${sale.commission_amt.toFixed(2)}</p>
                                        </td>
                                        <td className="border-b border-[#eee] py-5 px-4 dark:border-strokedark">
                                            <p className="text-primary font-medium">${sale.payout_amt.toFixed(2)}</p>
                                        </td>
                                    </tr>
                                ))
                            )}
                        </tbody>
                    </table>
                </div>
            </div>
        </>
    );
}
