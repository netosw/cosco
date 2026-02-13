import { useState } from 'react';

interface UseSidebarReturn {
    sidebarOpen: boolean;
    setSidebarOpen: (arg: boolean) => void;
}

const useSidebar = (): UseSidebarReturn => {
    const [sidebarOpen, setSidebarOpen] = useState<boolean>(true); // Default open on desktop

    return {
        sidebarOpen,
        setSidebarOpen,
    };
};

export default useSidebar;
