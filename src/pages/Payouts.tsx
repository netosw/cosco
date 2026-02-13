import { useEffect, useState } from 'react';
import { supabase } from '../lib/supabase';
import { cn } from '../lib/utils';
import { ChevronDown, ChevronRight, Printer } from 'lucide-react';

type PendingItem = {
    id: string;
    name: string;
    payout_amt: number;
    sale_date: string;
    sale_id: string;
};

type SupplierGroup = {
    supplier_id: string;
    supplier_name: string;
    total_pending: number;
    items: PendingItem[];
    isOpen: boolean;
};

type PayoutRecord = {
    id: string;
    amount: number;
    payment_date: string;
    supplier: { name: string };
    sales: {
        id: string;
        sale_price: number;
        commission_amt: number;
        payout_amt: number;
        items: { name: string };
    }[];
    isOpen?: boolean;
};

export default function Payouts() {
    const [activeTab, setActiveTab] = useState<'pending' | 'history'>('pending');
    const [groups, setGroups] = useState<SupplierGroup[]>([]);
    const [history, setHistory] = useState<PayoutRecord[]>([]);
    const [loading, setLoading] = useState(true);
    const [selectedItems, setSelectedItems] = useState<Set<string>>(new Set());
    const [processing, setProcessing] = useState(false);

    useEffect(() => {
        if (activeTab === 'pending') fetchPendingPayouts();
        else fetchPayoutHistory();
    }, [activeTab]);

    async function fetchPendingPayouts() {
        setLoading(true);
        const { data, error } = await supabase
            .from('sales')
            .select('id, payout_amt, sale_date, items!inner(id, name, status, supplier_id, suppliers!inner(id, name))')
            .eq('items.status', 'SOLD');

        if (error) {
            console.error('Error fetching pending payouts:', error);
        } else {
            const grouped: Record<string, SupplierGroup> = {};
            data?.forEach((sale: any) => {
                const supId = sale.items.supplier_id;
                const supName = sale.items.suppliers.name;
                if (!grouped[supId]) {
                    grouped[supId] = { supplier_id: supId, supplier_name: supName, total_pending: 0, items: [], isOpen: false };
                }
                grouped[supId].items.push({
                    id: sale.items.id,
                    name: sale.items.name,
                    payout_amt: sale.payout_amt,
                    sale_date: sale.sale_date,
                    sale_id: sale.id
                });
                grouped[supId].total_pending += sale.payout_amt;
            });
            setGroups(Object.values(grouped));
        }
        setLoading(false);
    }

    async function fetchPayoutHistory() {
        setLoading(true);
        const { data, error } = await supabase
            .from('payouts')
            .select('*, supplier:suppliers(name), sales(*, items(name))')
            .order('payment_date', { ascending: false });

        if (error) {
            console.error('Error fetching history:', error);
        } else {
            setHistory(data || []);
        }
        setLoading(false);
    }

    const toggleGroup = (supplierId: string) => {
        setGroups(groups.map(g => g.supplier_id === supplierId ? { ...g, isOpen: !g.isOpen } : g));
    };

    const toggleHistoryItem = (payoutId: string) => {
        setHistory(history.map(h => h.id === payoutId ? { ...h, isOpen: !h.isOpen } : h));
    };

    const toggleSelection = (itemId: string) => {
        const next = new Set(selectedItems);
        if (next.has(itemId)) next.delete(itemId);
        else next.add(itemId);
        setSelectedItems(next);
    };

    const processPayout = async () => {
        if (selectedItems.size === 0) return;
        setProcessing(true);

        // Logic: Group selected items by supplier
        const itemsToPay: PendingItem[] = [];
        groups.forEach(g => g.items.forEach(i => { if (selectedItems.has(i.id)) itemsToPay.push(i); }));

        const bySupplier: Record<string, { amount: number, itemIds: string[], saleIds: string[] }> = {};
        for (const item of itemsToPay) {
            const g = groups.find(grp => grp.items.some(gi => gi.id === item.id));
            if (g) {
                if (!bySupplier[g.supplier_id]) bySupplier[g.supplier_id] = { amount: 0, itemIds: [], saleIds: [] };
                bySupplier[g.supplier_id].amount += item.payout_amt;
                bySupplier[g.supplier_id].itemIds.push(item.id);
                bySupplier[g.supplier_id].saleIds.push(item.sale_id);
            }
        }

        for (const [supId, info] of Object.entries(bySupplier)) {
            const { data: payoutData } = await supabase.from('payouts').insert([{
                supplier_id: supId,
                amount: info.amount,
                payment_date: new Date().toISOString()
            }]).select();

            if (payoutData) {
                const payoutId = payoutData[0].id;
                await supabase.from('sales').update({ payout_id: payoutId }).in('id', info.saleIds);
                await supabase.from('items').update({ status: 'PAID' }).in('id', info.itemIds);
            }
        }

        setProcessing(false);
        setSelectedItems(new Set());
        fetchPendingPayouts();
    };

    const totalSelected = groups.reduce((sum, g) => {
        return sum + g.items.reduce((isum, item) => selectedItems.has(item.id) ? isum + item.payout_amt : isum, 0);
    }, 0);

    const printStatement = () => {
        alert("Feature: This would open a print-friendly PDF of the statement.");
    };

    return (
        <>
            <div className="mb-6 flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
                <h2 className="text-title-md2 font-semibold text-black dark:text-white">
                    Payouts
                </h2>

                {activeTab === 'pending' && (
                    <div className="flex items-center gap-4">
                        <div className="text-lg font-bold text-black dark:text-white">
                            Selected: <span className="text-primary">${totalSelected.toFixed(2)}</span>
                        </div>
                        <button
                            onClick={processPayout}
                            disabled={selectedItems.size === 0 || processing}
                            className="inline-flex items-center justify-center rounded-md bg-success py-2 px-6 text-center font-medium text-white hover:bg-opacity-90 disabled:opacity-50"
                        >
                            {processing ? 'Processing...' : 'Pay Selected'}
                        </button>
                    </div>
                )}
            </div>

            <div className="rounded-sm border border-stroke bg-white shadow-default dark:border-strokedark dark:bg-boxdark">
                <div className="border-b border-stroke px-4 dark:border-strokedark sm:px-6 xl:px-9">
                    <nav className="-mb-px flex space-x-8">
                        <button
                            onClick={() => setActiveTab('pending')}
                            className={cn(
                                activeTab === 'pending' ? 'border-primary text-primary' : 'border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300',
                                'whitespace-nowrap py-4 px-1 border-b-2 font-medium text-sm'
                            )}
                        >
                            Pending Payouts
                        </button>
                        <button
                            onClick={() => setActiveTab('history')}
                            className={cn(
                                activeTab === 'history' ? 'border-primary text-primary' : 'border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300',
                                'whitespace-nowrap py-4 px-1 border-b-2 font-medium text-sm'
                            )}
                        >
                            Payout History
                        </button>
                    </nav>
                </div>

                <div className="p-4 sm:p-6 xl:p-9">
                    {loading ? (
                        <div className="text-center text-gray-500">Loading...</div>
                    ) : activeTab === 'pending' ? (
                        groups.length === 0 ? (
                            <div className="text-center text-gray-500">No pending payouts found.</div>
                        ) : (
                            <div className="flex flex-col gap-4">
                                {groups.map(group => (
                                    <div key={group.supplier_id} className="rounded-sm border border-stroke bg-gray-2 dark:border-strokedark dark:bg-meta-4">
                                        <div
                                            className="flex items-center justify-between px-4 py-3 cursor-pointer"
                                            onClick={() => toggleGroup(group.supplier_id)}
                                        >
                                            <div className="flex items-center gap-2">
                                                {group.isOpen ? <ChevronDown className="w-5 h-5 text-black dark:text-white" /> : <ChevronRight className="w-5 h-5 text-black dark:text-white" />}
                                                <span className="font-semibold text-black dark:text-white">{group.supplier_name}</span>
                                                <span className="rounded-md bg-white py-0.5 px-2.5 text-xs font-medium text-black dark:bg-boxdark dark:text-white">{group.items.length} items</span>
                                            </div>
                                            <div className="font-bold text-black dark:text-white">${group.total_pending.toFixed(2)}</div>
                                        </div>
                                        {group.isOpen && (
                                            <div className="bg-white dark:bg-boxdark px-4 py-2 border-t border-stroke dark:border-strokedark">
                                                {group.items.map(item => (
                                                    <div key={item.id} className="flex items-center justify-between py-3 border-b border-stroke dark:border-strokedark last:border-0 hover:bg-gray-2 dark:hover:bg-meta-4 px-2 rounded">
                                                        <div className="flex items-center gap-3">
                                                            <input
                                                                type="checkbox"
                                                                checked={selectedItems.has(item.id)}
                                                                onChange={() => toggleSelection(item.id)}
                                                                className="h-5 w-5 rounded border-gray-300 text-primary focus:ring-primary"
                                                            />
                                                            <div>
                                                                <div className="text-sm font-medium text-black dark:text-white">{item.name}</div>
                                                                <div className="text-xs">Sold: {new Date(item.sale_date).toLocaleDateString()}</div>
                                                            </div>
                                                        </div>
                                                        <div className="text-sm font-medium text-black dark:text-white">${item.payout_amt.toFixed(2)}</div>
                                                    </div>
                                                ))}
                                            </div>
                                        )}
                                    </div>
                                ))}
                            </div>
                        )
                    ) : (
                        history.length === 0 ? (
                            <div className="text-center text-gray-500">No history found.</div>
                        ) : (
                            <div className="flex flex-col gap-4">
                                {history.map(record => (
                                    <div key={record.id} className="rounded-sm border border-stroke bg-white dark:border-strokedark dark:bg-boxdark">
                                        <div
                                            className="flex items-center justify-between px-4 py-4 cursor-pointer hover:bg-gray-2 dark:hover:bg-meta-4"
                                            onClick={() => toggleHistoryItem(record.id)}
                                        >
                                            <div className="flex items-center gap-2">
                                                {record.isOpen ? <ChevronDown className="w-5 h-5" /> : <ChevronRight className="w-5 h-5" />}
                                                <div>
                                                    <span className="block font-semibold text-black dark:text-white">{record.supplier?.name}</span>
                                                    <span className="text-sm">{new Date(record.payment_date).toLocaleDateString()}</span>
                                                </div>
                                            </div>
                                            <div className="flex items-center gap-4">
                                                <div className="font-bold text-black dark:text-white">${record.amount.toFixed(2)}</div>
                                                <button
                                                    onClick={(e) => { e.stopPropagation(); printStatement(); }}
                                                    className="hover:text-primary"
                                                    title="Print Statement"
                                                >
                                                    <Printer className="w-5 h-5" />
                                                </button>
                                            </div>
                                        </div>
                                        {record.isOpen && (
                                            <div className="bg-gray-2 dark:bg-meta-4 px-6 py-4 border-t border-stroke dark:border-strokedark">
                                                <table className="w-full text-sm">
                                                    <thead>
                                                        <tr className="text-left text-gray-500">
                                                            <th className="pb-2">Item</th>
                                                            <th className="pb-2 text-right">Sale Price</th>
                                                            <th className="pb-2 text-right">Commission</th>
                                                            <th className="pb-2 text-right">Payout</th>
                                                        </tr>
                                                    </thead>
                                                    <tbody className="text-black dark:text-white">
                                                        {record.sales?.map(sale => (
                                                            <tr key={sale.id}>
                                                                <td className="py-1">{sale.items?.name}</td>
                                                                <td className="py-1 text-right">${sale.sale_price.toFixed(2)}</td>
                                                                <td className="py-1 text-right text-red-500">-${sale.commission_amt.toFixed(2)}</td>
                                                                <td className="py-1 text-right font-medium text-primary">${sale.payout_amt.toFixed(2)}</td>
                                                            </tr>
                                                        ))}
                                                    </tbody>
                                                </table>
                                            </div>
                                        )}
                                    </div>
                                ))}
                            </div>
                        )
                    )}
                </div>
            </div>
        </>
    );
}
