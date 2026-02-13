import { Link } from 'react-router-dom';
import { supabase } from '../lib/supabase';
import { useEffect, useState } from 'react';
import { User } from 'lucide-react';

const ChatCard = () => {
    const [suppliers, setSuppliers] = useState<{ id: string, name: string, created_at: string }[]>([]);

    useEffect(() => {
        fetchBrief();
    }, []);

    async function fetchBrief() {
        // Just fetch recent suppliers as a "new joins" list for now
        const { data } = await supabase.from('suppliers').select('id, name, created_at').order('created_at', { ascending: false }).limit(5);
        if (data) setSuppliers(data);
    }

    return (
        <div className="col-span-12 rounded-sm border border-stroke bg-white py-6 shadow-default dark:border-strokedark dark:bg-boxdark xl:col-span-4">
            <h4 className="mb-6 px-7.5 text-xl font-semibold text-black dark:text-white">
                New Suppliers
            </h4>

            <div>
                {suppliers.map((supplier) => (
                    <Link
                        to="/suppliers"
                        className="flex items-center gap-5 py-3 px-7.5 hover:bg-gray-3 dark:hover:bg-meta-4"
                        key={supplier.id}
                    >
                        <div className="relative h-14 w-14 rounded-full bg-gray-200 flex items-center justify-center">
                            <User className="h-6 w-6 text-primary" />
                            <span className="absolute right-0 bottom-0 h-3.5 w-3.5 rounded-full border-2 border-white bg-meta-3"></span>
                        </div>

                        <div className="flex flex-1 items-center justify-between">
                            <div>
                                <h5 className="font-medium text-black dark:text-white">
                                    {supplier.name}
                                </h5>
                                <p>
                                    <span className="text-sm text-black dark:text-white">
                                        Joined {new Date(supplier.created_at).toLocaleDateString()}
                                    </span>
                                </p>
                            </div>
                        </div>
                    </Link>
                ))}
            </div>
        </div>
    );
};

export default ChatCard;
