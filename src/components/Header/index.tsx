import { Menu, Bell, Search, ChevronDown } from 'lucide-react';
import { Link } from 'react-router-dom';

interface HeaderProps {
    sidebarOpen: boolean;
    setSidebarOpen: (arg: boolean) => void;
}

export default function Header({ sidebarOpen, setSidebarOpen }: HeaderProps) {
    return (
        <header className="sticky top-0 z-40 flex w-full bg-white drop-shadow-sm border-b border-stroke">
            <div className="flex flex-grow items-center justify-between px-4 py-4 shadow-sm md:px-6 2xl:px-11">
                <div className="flex items-center gap-2 sm:gap-4 lg:hidden">
                    <button
                        aria-controls="sidebar"
                        onClick={(e) => {
                            e.stopPropagation();
                            setSidebarOpen(!sidebarOpen);
                        }}
                        className="z-50 block rounded-sm border border-stroke bg-white p-1.5 shadow-sm lg:hidden"
                    >
                        <Menu className="h-5 w-5" />
                    </button>

                    <Link className="block flex-shrink-0 lg:hidden font-bold" to="/">
                        {/* Mobile Logo Fallback */}
                        Bazaar
                    </Link>
                </div>

                <div className="hidden sm:block">
                    <form action="https://formbold.com/s/unique_form_id" method="POST">
                        <div className="relative">
                            <button className="absolute left-0 top-1/2 -translate-y-1/2 hover:text-primary">
                                <Search className="h-5 w-5 text-gray-400" />
                            </button>

                            <input
                                type="text"
                                placeholder="Search or type command..."
                                className="w-full bg-transparent pl-9 pr-4 font-medium focus:outline-none xl:w-96 placeholder-gray-500 text-black"
                            />

                            <div className="absolute right-0 top-1/2 -translate-y-1/2 hidden lg:block">
                                <span className="rounded bg-gray-100 px-2 py-0.5 text-xs font-medium text-gray-500 border border-gray-200">⌘K</span>
                            </div>
                        </div>
                    </form>
                </div>

                <div className="flex items-center gap-3 2xl:gap-7">
                    <ul className="flex items-center gap-2 2xl:gap-4">
                        <li className="relative">
                            <button className="relative flex h-8.5 w-8.5 items-center justify-center rounded-full border-[0.5px] border-stroke bg-gray hover:text-primary">
                                <Bell className="h-5 w-5 text-gray-500" />
                                <span className="absolute -top-0.5 right-0 z-1 h-2 w-2 rounded-full bg-red-500 inline">
                                    <span className="absolute -z-1 inline-flex h-full w-full animate-ping rounded-full bg-red-500 opacity-75"></span>
                                </span>
                            </button>
                        </li>
                    </ul>

                    <div className="relative flex items-center gap-4">
                        <div className="hidden text-right lg:block">
                            <span className="block text-sm font-medium text-black">Admin User</span>
                            <span className="block text-xs text-gray-500">Owner</span>
                        </div>

                        <div className="h-12 w-12 rounded-full overflow-hidden border border-stroke">
                            <img src="https://ui-avatars.com/api/?name=Admin+User&background=0D8ABC&color=fff" alt="User" />
                        </div>

                        <ChevronDown className="h-4 w-4 hidden sm:block text-gray-500" />
                    </div>
                </div>
            </div>
        </header>
    );
}
