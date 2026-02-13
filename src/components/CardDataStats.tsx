import React, { type ReactNode } from 'react';

interface CardDataStatsProps {
    title: string;
    total: string;
    rate?: string;
    levelUp?: boolean;
    levelDown?: boolean;
    children: ReactNode;
}

const CardDataStats: React.FC<CardDataStatsProps> = ({
    title,
    total,
    rate,
    levelUp,
    levelDown,
    children,
}) => {
    return (
        <div className="rounded-sm border border-stroke bg-white py-6 px-8 shadow-sm">
            <div className="flex h-12 w-12 items-center justify-center rounded-full bg-meta-2 mb-4">
                {children}
            </div>

            <div className="mt-4">
                <div>
                    <span className="text-sm font-medium text-gray-500 block mb-1">{title}</span>
                    <div className="flex items-center justify-between">
                        <h4 className="text-title-md font-bold text-black">
                            {total}
                        </h4>

                        {rate && (
                            <span
                                className={`flex items-center gap-1 text-sm font-medium ${levelUp && 'text-meta-3 bg-meta-3/10 px-2 py-0.5 rounded-md'
                                    } ${levelDown && 'text-meta-5 bg-meta-5/10 px-2 py-0.5 rounded-md'} `}
                            >
                                {rate}

                                {levelUp && (
                                    <svg
                                        className="fill-meta-3"
                                        width="10"
                                        height="11"
                                        viewBox="0 0 10 11"
                                        fill="none"
                                        xmlns="http://www.w3.org/2000/svg"
                                    >
                                        <path
                                            d="M4.35716 2.47737L0.908974 5.82987L5.0443e-07 4.94612L5 0.0848689L10 4.94612L9.09103 5.82987L5.64284 2.47737L5.64284 10.0849L4.35716 10.0849L4.35716 2.47737Z"
                                            fill=""
                                        />
                                    </svg>
                                )}

                                {levelDown && (
                                    <svg
                                        className="fill-meta-5"
                                        width="10"
                                        height="11"
                                        viewBox="0 0 10 11"
                                        fill="none"
                                        xmlns="http://www.w3.org/2000/svg"
                                    >
                                        <path
                                            d="M5.64284 8.53232L9.09103 5.17983L10 6.06358L5 10.9249L0 6.06358L0.908973 5.17983L4.35716 8.53232L4.35716 0.92482L5.64284 0.92482L5.64284 8.53232Z"
                                            fill=""
                                        />
                                    </svg>
                                )}
                            </span>
                        )}
                    </div>
                </div>
            </div>
        </div>
    );
};

export default CardDataStats;
