import CardDataStats from '../components/CardDataStats';
import TableOne from '../components/TableOne';
import ChatCard from '../components/ChatCard';
import ChartRevenue from '../components/ChartRevenue';
import ChartTarget from '../components/ChartTarget';
import { DollarSign, ShoppingBag, Users, Package } from 'lucide-react';

export default function Dashboard() {
    return (
        <>
            <div className="grid grid-cols-1 gap-4 md:grid-cols-2 md:gap-6 xl:grid-cols-4 2xl:gap-8">
                <CardDataStats title="Total Revenue" total="$3,456.00" rate="0.43%" levelUp>
                    <DollarSign className="text-primary" />
                </CardDataStats>
                <CardDataStats title="Total Sales" total="45" rate="4.35%" levelUp>
                    <ShoppingBag className="text-primary" />
                </CardDataStats>
                <CardDataStats title="Active Suppliers" total="12" rate="2.59%" levelUp>
                    <Users className="text-primary" />
                </CardDataStats>
                <CardDataStats title="Inventory Items" total="340" rate="0.95%" levelDown>
                    <Package className="text-primary" />
                </CardDataStats>
            </div>

            <div className="mt-4 grid grid-cols-12 gap-4 md:mt-6 md:gap-6 2xl:mt-8 2xl:gap-8">
                <ChartRevenue />
                <ChartTarget />
                <div className="col-span-12 xl:col-span-8">
                    <TableOne />
                </div>
                <ChatCard />
            </div>
        </>
    );
}
