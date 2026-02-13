import { useEffect, useRef } from 'react';
import { NavLink } from 'react-router-dom';
import { LayoutDashboard, Settings, Package, ShoppingCart, Users, ArrowLeft, Calendar, User, Table } from 'lucide-react';
import { cn } from '../../lib/utils'; // Assuming this utility exists

interface SidebarProps {
    sidebarOpen: boolean;
    setSidebarOpen: (arg: boolean) => void;
}

export default function Sidebar({ sidebarOpen, setSidebarOpen }: SidebarProps) {
    const trigger = useRef<any>(null);
    const sidebar = useRef<any>(null);

    // Close sidebar on click outside
    useEffect(() => {
        const clickHandler = ({ target }: MouseEvent) => {
            if (!sidebar.current || !trigger.current) return;
            if (
                !sidebarOpen ||
                sidebar.current.contains(target) ||
                trigger.current.contains(target)
            )
                return;
            setSidebarOpen(false);
        };
        document.addEventListener('click', clickHandler);
        return () => document.removeEventListener('click', clickHandler);
    }, [sidebarOpen]);

    return (
        <aside
            ref={sidebar}
            className={cn(
                "absolute left-0 top-0 z-50 flex h-screen w-72 flex-col overflow-y-hidden bg-white duration-300 ease-linear dark:bg-boxdark lg:static lg:translate-x-0 border-r border-stroke dark:border-strokedark",
                sidebarOpen ? "translate-x-0" : "-translate-x-full"
            )}
        >
            {/* <!-- SIDEBAR HEADER --> */}
            <div className="flex items-center justify-between gap-2 px-6 py-5.5 lg:py-6.5">
                <NavLink to="/">
                    <div className="flex items-center gap-2">
                        <div className="flex h-10 w-10 items-center justify-center rounded-lg bg-primary">
                            <svg
                                className="fill-white"
                                width="20"
                                height="20"
                                viewBox="0 0 32 32"
                                xmlns="http://www.w3.org/2000/svg"
                            >
                                <path d="M16 0C7.16344 0 0 7.16344 0 16C0 24.8366 7.16344 32 16 32C24.8366 32 32 24.8366 32 16C32 7.16344 24.8366 0 16 0ZM16 28C9.37258 28 4 22.6274 4 16C4 9.37258 9.37258 4 16 4C22.6274 4 28 9.37258 28 16C28 22.6274 22.6274 28 16 28Z" />
                            </svg>
                        </div>
                        <span className="text-xl font-bold text-black dark:text-white">Cosco</span>
                    </div>
                </NavLink>

                <button
                    ref={trigger}
                    onClick={() => setSidebarOpen(!sidebarOpen)}
                    aria-controls="sidebar"
                    aria-expanded={sidebarOpen}
                    className="block lg:hidden"
                >
                    <ArrowLeft className="h-6 w-6 text-black dark:text-white" />
                </button>
            </div>
            {/* <!-- SIDEBAR HEADER --> */}

            <div className="no-scrollbar flex flex-col overflow-y-auto duration-300 ease-linear">
                {/* <!-- Sidebar Menu --> */}
                <nav className="mt-5 py-4 px-4 lg:mt-9 lg:px-6">
                    {/* <!-- Menu Group --> */}
                    <div>
                        <h3 className="mb-4 ml-4 text-sm font-semibold text-bodydark2">
                            MENU
                        </h3>

                        <ul className="mb-6 flex flex-col gap-1.5">
                            {/* Dashboard Item */}
                            <li>
                                <NavLink
                                    to="/"
                                    className={({ isActive }) =>
                                        "group relative flex items-center gap-2.5 rounded-sm py-2 px-4 font-medium duration-300 ease-in-out hover:bg-graydark dark:hover:bg-meta-4 " +
                                        (isActive
                                            ? "bg-primary/5 text-primary dark:bg-meta-4 dark:text-white"
                                            : "text-bodydark1 hover:bg-gray-2 hover:text-dark dark:text-bodydark1 dark:hover:bg-meta-4")
                                    }
                                >
                                    <LayoutDashboard className="h-5 w-5" />
                                    Dashboard
                                </NavLink>
                            </li>

                            {/* Functional Menu Items (Cosco Logic) */}
                            <li>
                                <NavLink
                                    to="/inventory"
                                    className={({ isActive }) =>
                                        "group relative flex items-center gap-2.5 rounded-sm py-2 px-4 font-medium duration-300 ease-in-out hover:bg-graydark dark:hover:bg-meta-4 " +
                                        (isActive
                                            ? "bg-primary/5 text-primary dark:bg-meta-4 dark:text-white"
                                            : "text-bodydark1 hover:bg-gray-2 hover:text-dark dark:text-bodydark1 dark:hover:bg-meta-4")
                                    }
                                >
                                    <Package className="h-5 w-5" />
                                    Inventory
                                </NavLink>
                            </li>

                            <li>
                                <NavLink
                                    to="/sales"
                                    className={({ isActive }) =>
                                        "group relative flex items-center gap-2.5 rounded-sm py-2 px-4 font-medium duration-300 ease-in-out hover:bg-graydark dark:hover:bg-meta-4 " +
                                        (isActive
                                            ? "bg-primary/5 text-primary dark:bg-meta-4 dark:text-white"
                                            : "text-bodydark1 hover:bg-gray-2 hover:text-dark dark:text-bodydark1 dark:hover:bg-meta-4")
                                    }
                                >
                                    <ShoppingCart className="h-5 w-5" />
                                    Sales
                                </NavLink>
                            </li>

                            <li>
                                <NavLink
                                    to="/suppliers"
                                    className={({ isActive }) =>
                                        "group relative flex items-center gap-2.5 rounded-sm py-2 px-4 font-medium duration-300 ease-in-out hover:bg-graydark dark:hover:bg-meta-4 " +
                                        (isActive
                                            ? "bg-primary/5 text-primary dark:bg-meta-4 dark:text-white"
                                            : "text-bodydark1 hover:bg-gray-2 hover:text-dark dark:text-bodydark1 dark:hover:bg-meta-4")
                                    }
                                >
                                    <Users className="h-5 w-5" />
                                    Suppliers
                                </NavLink>
                            </li>
                        </ul>

                        {/* Second Group for Visual Match */}
                        <h3 className="mb-4 ml-4 text-sm font-semibold text-bodydark2 mt-9">
                            SUPPORT
                        </h3>

                        <ul className="mb-6 flex flex-col gap-1.5">
                            <li>
                                <NavLink
                                    to="/calendar"
                                    className={({ isActive }) =>
                                        "group relative flex items-center gap-2.5 rounded-sm py-2 px-4 font-medium duration-300 ease-in-out hover:bg-graydark dark:hover:bg-meta-4 " +
                                        (isActive
                                            ? "bg-primary/5 text-primary dark:bg-meta-4 dark:text-white"
                                            : "text-bodydark1 hover:bg-gray-2 hover:text-dark dark:text-bodydark1 dark:hover:bg-meta-4")
                                    }
                                >
                                    <Calendar className="h-5 w-5" />
                                    Calendar
                                </NavLink>
                            </li>

                            <li>
                                <NavLink
                                    to="/profile"
                                    className={({ isActive }) =>
                                        "group relative flex items-center gap-2.5 rounded-sm py-2 px-4 font-medium duration-300 ease-in-out hover:bg-graydark dark:hover:bg-meta-4 " +
                                        (isActive
                                            ? "bg-primary/5 text-primary dark:bg-meta-4 dark:text-white"
                                            : "text-bodydark1 hover:bg-gray-2 hover:text-dark dark:text-bodydark1 dark:hover:bg-meta-4")
                                    }
                                >
                                    <User className="h-5 w-5" />
                                    Profile
                                </NavLink>
                            </li>

                            <li>
                                <NavLink
                                    to="/tables"
                                    className={({ isActive }) =>
                                        "group relative flex items-center gap-2.5 rounded-sm py-2 px-4 font-medium duration-300 ease-in-out hover:bg-graydark dark:hover:bg-meta-4 " +
                                        (isActive
                                            ? "bg-primary/5 text-primary dark:bg-meta-4 dark:text-white"
                                            : "text-bodydark1 hover:bg-gray-2 hover:text-dark dark:text-bodydark1 dark:hover:bg-meta-4")
                                    }
                                >
                                    <Table className="h-5 w-5" />
                                    Tables
                                </NavLink>
                            </li>

                            <li>
                                <NavLink
                                    to="/settings"
                                    className={({ isActive }) =>
                                        "group relative flex items-center gap-2.5 rounded-sm py-2 px-4 font-medium duration-300 ease-in-out hover:bg-graydark dark:hover:bg-meta-4 " +
                                        (isActive
                                            ? "bg-primary/5 text-primary dark:bg-meta-4 dark:text-white"
                                            : "text-bodydark1 hover:bg-gray-2 hover:text-dark dark:text-bodydark1 dark:hover:bg-meta-4")
                                    }
                                >
                                    <Settings className="h-5 w-5" />
                                    Settings
                                </NavLink>
                            </li>
                        </ul>
                    </div>
                </nav>
            </div>
        </aside>
    );
}
