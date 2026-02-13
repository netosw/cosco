import { useEffect, useRef, useState } from 'react';

interface UseClickOutsideReturn {
    triggerRef: React.RefObject<any>;
    nodeRef: React.RefObject<any>;
    show: boolean;
    setShow: (val: boolean) => void;
}

const useClickOutside = (initial: boolean = false): UseClickOutsideReturn => {
    const [show, setShow] = useState<boolean>(initial);
    const triggerRef = useRef<HTMLElement>(null);
    const nodeRef = useRef<HTMLElement>(null);

    useEffect(() => {
        const clickHandler = ({ target }: MouseEvent) => {
            if (!triggerRef.current || !nodeRef.current) return;
            if (
                !show ||
                triggerRef.current.contains(target as Node) ||
                nodeRef.current.contains(target as Node)
            )
                return;
            setShow(false);
        };

        document.addEventListener('click', clickHandler);
        return () => document.removeEventListener('click', clickHandler);
    }, [show]);

    return {
        triggerRef,
        nodeRef,
        show,
        setShow,
    };
};

export default useClickOutside;
