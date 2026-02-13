import React, { useState } from 'react';
import { supabase } from '../lib/supabase';
import { X } from 'lucide-react';

interface Item {
    id: string;
    name: string;
    asking_price: number;
    commission_rate: number;
}

interface SellItemModalProps {
    item: Item | null;
    onClose: () => void;
    onSuccess: () => void;
}

export default function SellItemModal({ item, onClose, onSuccess }: SellItemModalProps) {
    const [salePrice, setSalePrice] = useState<string>('');
    const [loading, setLoading] = useState(false);

    React.useEffect(() => {
        if (item) {
            setSalePrice(item.asking_price.toString());
        }
    }, [item]);

    if (!item) return null;

    const price = parseFloat(salePrice) || 0;
    const commission = price * item.commission_rate;
    const payout = price - commission;

    async function handleSubmit(e: React.FormEvent) {
        e.preventDefault();
        setLoading(true);

        const { error: saleError } = await supabase.from('sales').insert([{
            item_id: item!.id,
            sale_price: price,
            commission_amt: commission,
            payout_amt: payout,
            sale_date: new Date().toISOString()
        }]);

        if (saleError) {
            alert('Error recording sale: ' + saleError.message);
            setLoading(false);
            return;
        }

        const { error: itemError } = await supabase.from('items')
            .update({ status: 'SOLD' })
            .eq('id', item!.id);

        setLoading(false);

        if (itemError) {
            alert('Sale recorded but failed to update item status: ' + itemError.message);
        } else {
            onSuccess();
            onClose();
        }
    }

    return (
        <div className="fixed inset-0 z-999999 flex items-center justify-center bg-black bg-opacity-50 backdrop-blur-sm">
            <div className="w-full max-w-md rounded-sm border border-stroke bg-white p-4 shadow-default dark:border-strokedark dark:bg-boxdark p-8 sm:p-12.5 xl:p-10 relative">
                <button onClick={onClose} className="absolute top-4 right-4 text-black hover:text-primary dark:text-white">
                    <X className="w-6 h-6" />
                </button>
                <h3 className="mb-6 text-xl font-bold text-black dark:text-white sm:text-2xl">
                    Sell Item: {item.name}
                </h3>
                <form onSubmit={handleSubmit}>
                    <div className="mb-6">
                        <label className="mb-2.5 block font-medium text-black dark:text-white">Sale Price</label>
                        <div className="relative">
                            <span className="absolute top-1/2 left-4 -translate-y-1/2 text-gray-500">$</span>
                            <input
                                type="number"
                                step="0.01"
                                required
                                value={salePrice}
                                onChange={(e) => setSalePrice(e.target.value)}
                                className="w-full rounded-lg border border-stroke bg-transparent py-4 pl-10 pr-10 outline-none focus:border-primary focus-visible:shadow-none dark:border-form-strokedark dark:bg-form-input dark:focus:border-primary font-bold text-lg"
                            />
                        </div>
                    </div>

                    <div className="mb-6 rounded-sm bg-gray-2 p-4 dark:bg-meta-4 text-sm">
                        <div className="flex justify-between mb-2">
                            <span className="text-gray-600 dark:text-gray-400">Commission Rate:</span>
                            <span className="font-medium text-black dark:text-white">{(item.commission_rate * 100).toFixed(0)}%</span>
                        </div>
                        <div className="flex justify-between mb-2">
                            <span className="text-gray-600 dark:text-gray-400">Commission Amount:</span>
                            <span className="font-medium text-success">${commission.toFixed(2)}</span>
                        </div>
                        <div className="flex justify-between border-t border-stroke dark:border-strokedark pt-2 mt-2">
                            <span className="font-bold text-black dark:text-white">Supplier Payout:</span>
                            <span className="font-bold text-primary">${payout.toFixed(2)}</span>
                        </div>
                    </div>

                    <div className="flex justify-end gap-4">
                        <button
                            type="button"
                            onClick={onClose}
                            className="flex justify-center rounded border border-stroke py-2 px-6 font-medium text-black hover:shadow-1 dark:border-strokedark dark:text-white"
                        >
                            Cancel
                        </button>
                        <button
                            type="submit"
                            disabled={loading}
                            className="flex justify-center rounded bg-success py-2 px-6 font-medium text-white hover:bg-opacity-90 disabled:opacity-50"
                        >
                            {loading ? 'Processing...' : 'Confirm Sale'}
                        </button>
                    </div>
                </form>
            </div>
        </div>
    );
}
