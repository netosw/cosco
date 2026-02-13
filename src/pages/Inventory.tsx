import { useEffect, useState } from 'react';
import { supabase } from '../lib/supabase';
import { Plus, Filter } from 'lucide-react';
import { cn } from '../lib/utils';
import CreateItemModal from '../components/CreateItemModal';
import SellItemModal from '../components/SellItemModal';

type Item = {
    id: string;
    name: string;
    description: string;
    asking_price: number;
    status: 'AVAILABLE' | 'SOLD' | 'PAID';
    category: string;
    commission_rate: number;
    supplier_id: string;
    suppliers: { name: string } | null;
};

export default function Inventory() {
    const [items, setItems] = useState<Item[]>([]);
    const [loading, setLoading] = useState(true);
    const [isCreateModalOpen, setIsCreateModalOpen] = useState(false);
    const [itemToSell, setItemToSell] = useState<Item | null>(null);
    const [categoryFilter, setCategoryFilter] = useState<string>('All');

    useEffect(() => {
        fetchItems();
    }, []);

    async function fetchItems() {
        setLoading(true);
        const { data, error } = await supabase
            .from('items')
            .select('*, suppliers(name)')
            .order('created_at', { ascending: false });

        if (error) {
            console.error('Error fetching items:', error);
            if (!items.length) {
                // Mock data fallback used when DB connection fails or is empty initially for demo
                setItems([
                    {
                        id: '1',
                        name: 'Vintage Lamp (Mock)',
                        description: 'Brass, 1950s',
                        asking_price: 150,
                        status: 'AVAILABLE',
                        category: 'General',
                        commission_rate: 0.30,
                        supplier_id: '1',
                        suppliers: { name: 'John Doe' }
                    },
                ]);
            }
        } else {
            setItems(data || []);
        }
        setLoading(false);
    }

    const filteredItems = categoryFilter === 'All'
        ? items
        : items.filter(item => item.category === categoryFilter);

    return (
        <>
            <div className="mb-6 flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
                <h2 className="text-title-md2 font-semibold text-black dark:text-white">
                    Inventory
                </h2>
                <div className="flex gap-2">
                    <div className="relative">
                        <select
                            value={categoryFilter}
                            onChange={(e) => setCategoryFilter(e.target.value)}
                            className="appearance-none rounded border border-stroke bg-transparent py-3 px-12 outline-none transition focus:border-primary active:border-primary dark:border-form-strokedark dark:bg-form-input dark:focus:border-primary"
                        >
                            <option value="All">All Categories</option>
                            <option value="General">General</option>
                            <option value="Furniture">Furniture</option>
                            <option value="Non-Consignment">Non-Consignment</option>
                        </select>
                        <span className="absolute top-1/2 left-4 -translate-y-1/2">
                            <Filter className="h-5 w-5 text-gray-500" />
                        </span>
                    </div>

                    <button
                        onClick={() => setIsCreateModalOpen(true)}
                        className="inline-flex items-center justify-center gap-2.5 rounded-md bg-primary py-4 px-10 text-center font-medium text-white hover:bg-opacity-90 lg:px-8 xl:px-10"
                    >
                        <span>
                            <Plus className="h-5 w-5" />
                        </span>
                        Add Item
                    </button>
                </div>
            </div>

            <div className="rounded-sm border border-stroke bg-white px-5 pt-6 pb-2.5 shadow-default dark:border-strokedark dark:bg-boxdark sm:px-7.5 xl:pb-1">
                <div className="max-w-full overflow-x-auto">
                    <table className="w-full table-auto">
                        <thead>
                            <tr className="bg-gray-2 text-left dark:bg-meta-4">
                                <th className="min-w-[220px] py-4 px-4 font-medium text-black dark:text-white xl:pl-11">Item</th>
                                <th className="min-w-[150px] py-4 px-4 font-medium text-black dark:text-white">Category</th>
                                <th className="min-w-[150px] py-4 px-4 font-medium text-black dark:text-white">Supplier</th>
                                <th className="min-w-[120px] py-4 px-4 font-medium text-black dark:text-white">Price</th>
                                <th className="py-4 px-4 font-medium text-black dark:text-white">Status</th>
                                <th className="py-4 px-4 font-medium text-black dark:text-white">Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            {loading ? (
                                <tr><td colSpan={6} className="py-5 text-center">Loading...</td></tr>
                            ) : filteredItems.length === 0 ? (
                                <tr><td colSpan={6} className="py-5 text-center text-gray-500">No items found.</td></tr>
                            ) : (
                                filteredItems.map((item) => (
                                    <tr key={item.id}>
                                        <td className="border-b border-[#eee] py-5 px-4 pl-9 dark:border-strokedark xl:pl-11">
                                            <h5 className="font-medium text-black dark:text-white">{item.name}</h5>
                                            <p className="text-sm">{item.description}</p>
                                        </td>
                                        <td className="border-b border-[#eee] py-5 px-4 dark:border-strokedark">
                                            <p className="text-black dark:text-white">{item.category}</p>
                                        </td>
                                        <td className="border-b border-[#eee] py-5 px-4 dark:border-strokedark">
                                            <p className="text-black dark:text-white">{item.suppliers?.name || 'Unknown'}</p>
                                        </td>
                                        <td className="border-b border-[#eee] py-5 px-4 dark:border-strokedark">
                                            <p className="text-black dark:text-white">${item.asking_price.toFixed(2)}</p>
                                        </td>
                                        <td className="border-b border-[#eee] py-5 px-4 dark:border-strokedark">
                                            <p className={cn(
                                                "inline-flex rounded-full bg-opacity-10 py-1 px-3 text-sm font-medium",
                                                item.status === 'AVAILABLE' ? "bg-success text-success" :
                                                    item.status === 'SOLD' ? "bg-warning text-warning" :
                                                        "bg-gray text-gray-500"
                                            )}>
                                                {item.status}
                                            </p>
                                        </td>
                                        <td className="border-b border-[#eee] py-5 px-4 dark:border-strokedark">
                                            <div className="flex items-center space-x-3.5">
                                                {item.status === 'AVAILABLE' && (
                                                    <button
                                                        onClick={() => setItemToSell(item)}
                                                        className="hover:text-success font-medium"
                                                    >
                                                        Sell
                                                    </button>
                                                )}
                                                <button className="hover:text-primary">Edit</button>
                                            </div>
                                        </td>
                                    </tr>
                                ))
                            )}
                        </tbody>
                    </table>
                </div>
            </div>

            <CreateItemModal
                isOpen={isCreateModalOpen}
                onClose={() => setIsCreateModalOpen(false)}
                onSuccess={fetchItems}
            />

            <SellItemModal
                item={itemToSell}
                onClose={() => setItemToSell(null)}
                onSuccess={fetchItems}
            />
        </>
    );
}
