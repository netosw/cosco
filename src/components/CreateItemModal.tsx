import React, { useEffect, useState } from 'react';
import { supabase } from '../lib/supabase';
import { X } from 'lucide-react';

interface CreateItemModalProps {
    isOpen: boolean;
    onClose: () => void;
    onSuccess: () => void;
}

export default function CreateItemModal({ isOpen, onClose, onSuccess }: CreateItemModalProps) {
    const [suppliers, setSuppliers] = useState<{ id: string, name: string }[]>([]);
    const [formData, setFormData] = useState({
        name: '',
        description: '',
        category: 'General',
        asking_price: '',
        supplier_id: '',
        commission_rate: 0.30
    });
    const [loading, setLoading] = useState(false);

    useEffect(() => {
        if (isOpen) {
            fetchSuppliers();
        }
    }, [isOpen]);

    async function fetchSuppliers() {
        const { data } = await supabase.from('suppliers').select('id, name');
        setSuppliers(data || []);
    }

    const handleCategoryChange = (e: React.ChangeEvent<HTMLSelectElement>) => {
        const cat = e.target.value;
        let rate = 0.30;
        if (cat === 'Furniture' || cat === 'Non-Consignment') {
            rate = 0.20;
        }
        setFormData({ ...formData, category: cat, commission_rate: rate });
    };

    async function handleSubmit(e: React.FormEvent) {
        e.preventDefault();
        setLoading(true);
        const { error } = await supabase.from('items').insert([{
            name: formData.name,
            description: formData.description,
            category: formData.category,
            asking_price: parseFloat(formData.asking_price),
            supplier_id: formData.supplier_id,
            commission_rate: formData.commission_rate
        }]);
        setLoading(false);

        if (error) {
            alert('Error creating item: ' + error.message);
        } else {
            onSuccess();
            onClose();
            setFormData({
                name: '',
                description: '',
                category: 'General',
                asking_price: '',
                supplier_id: '',
                commission_rate: 0.30
            });
        }
    }

    if (!isOpen) return null;

    return (
        <div className="fixed inset-0 z-999999 flex items-center justify-center bg-black bg-opacity-50 backdrop-blur-sm">
            <div className="w-full max-w-xl rounded-sm border border-stroke bg-white p-4 shadow-default dark:border-strokedark dark:bg-boxdark p-8 sm:p-12.5 xl:p-10 relative">
                <button onClick={onClose} className="absolute top-4 right-4 text-black hover:text-primary dark:text-white">
                    <X className="w-6 h-6" />
                </button>
                <h3 className="mb-6 text-xl font-bold text-black dark:text-white sm:text-2xl">
                    Add Inventory Item
                </h3>
                <form onSubmit={handleSubmit}>
                    <div className="mb-4 grid grid-cols-2 gap-4">
                        <div className="col-span-2">
                            <label className="mb-2.5 block font-medium text-black dark:text-white">Item Name</label>
                            <input
                                type="text"
                                required
                                value={formData.name}
                                onChange={e => setFormData({ ...formData, name: e.target.value })}
                                className="w-full rounded-lg border border-stroke bg-transparent py-4 pl-6 pr-10 outline-none focus:border-primary focus-visible:shadow-none dark:border-form-strokedark dark:bg-form-input dark:focus:border-primary"
                            />
                        </div>
                        <div className="col-span-2">
                            <label className="mb-2.5 block font-medium text-black dark:text-white">Description</label>
                            <textarea
                                value={formData.description}
                                onChange={e => setFormData({ ...formData, description: e.target.value })}
                                rows={2}
                                className="w-full rounded-lg border border-stroke bg-transparent py-4 pl-6 pr-10 outline-none focus:border-primary focus-visible:shadow-none dark:border-form-strokedark dark:bg-form-input dark:focus:border-primary"
                            />
                        </div>
                        <div>
                            <label className="mb-2.5 block font-medium text-black dark:text-white">Category</label>
                            <div className="relative z-20 bg-transparent dark:bg-form-input">
                                <select
                                    value={formData.category}
                                    onChange={handleCategoryChange}
                                    className="relative z-20 w-full appearance-none rounded border border-stroke bg-transparent py-3 px-5 outline-none transition focus:border-primary active:border-primary dark:border-form-strokedark dark:bg-form-input dark:focus:border-primary"
                                >
                                    <option value="General">General (30%)</option>
                                    <option value="Furniture">Furniture (20%)</option>
                                    <option value="Non-Consignment">Off-site (20%)</option>
                                </select>
                            </div>
                        </div>
                        <div>
                            <label className="mb-2.5 block font-medium text-black dark:text-white">Commission</label>
                            <input
                                type="number"
                                step="0.01"
                                readOnly
                                value={formData.commission_rate}
                                className="w-full rounded-lg border border-stroke bg-gray-100 py-3 pl-6 pr-10 dark:bg-meta-4"
                            />
                        </div>
                        <div>
                            <label className="mb-2.5 block font-medium text-black dark:text-white">Asking Price</label>
                            <input
                                type="number"
                                step="0.01"
                                required
                                value={formData.asking_price}
                                onChange={e => setFormData({ ...formData, asking_price: e.target.value })}
                                className="w-full rounded-lg border border-stroke bg-transparent py-3 pl-6 pr-10 outline-none focus:border-primary focus-visible:shadow-none dark:border-form-strokedark dark:bg-form-input dark:focus:border-primary"
                            />
                        </div>
                        <div>
                            <label className="mb-2.5 block font-medium text-black dark:text-white">Supplier</label>
                            <div className="relative z-20 bg-transparent dark:bg-form-input">
                                <select
                                    required
                                    value={formData.supplier_id}
                                    onChange={e => setFormData({ ...formData, supplier_id: e.target.value })}
                                    className="relative z-20 w-full appearance-none rounded border border-stroke bg-transparent py-3 px-5 outline-none transition focus:border-primary active:border-primary dark:border-form-strokedark dark:bg-form-input dark:focus:border-primary"
                                >
                                    <option value="">Select Supplier</option>
                                    {suppliers.map(s => <option key={s.id} value={s.id}>{s.name}</option>)}
                                </select>
                            </div>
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
                            className="flex justify-center rounded bg-primary py-2 px-6 font-medium text-gray hover:bg-opacity-90 disabled:opacity-50"
                        >
                            Save
                        </button>
                    </div>
                </form>
            </div>
        </div>
    );
}
