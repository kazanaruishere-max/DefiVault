import React from 'react';

type VaultCardProps = {
  name: string;
  symbol: string;
  tvl: string;
  apy: number;
  onDeposit: () => void;
  onWithdraw: () => void;
};

export const VaultCard = ({ name, symbol, tvl, apy, onDeposit, onWithdraw }: VaultCardProps) => {
  return (
    <div className="relative group overflow-hidden rounded-2xl bg-zinc-900 border border-zinc-800 hover:border-blue-500/50 transition-all duration-300">
      {/* Dynamic gradient background */}
      <div className="absolute inset-0 bg-gradient-to-br from-blue-500/5 to-indigo-500/5 opacity-0 group-hover:opacity-100 transition-opacity duration-300" />
      
      <div className="p-6 relative z-10">
        <div className="flex justify-between items-start mb-6">
          <div>
            <h3 className="text-xl font-bold text-white mb-1">{name}</h3>
            <p className="text-sm font-medium text-zinc-400">{symbol}</p>
          </div>
          <div className="flex flex-col items-end">
            <span className="text-2xl font-bold text-green-400">{apy.toFixed(2)}%</span>
            <span className="text-xs text-zinc-500 uppercase tracking-wider font-semibold">APY</span>
          </div>
        </div>

        <div className="space-y-4 mb-8">
          <div className="flex justify-between items-center py-2 border-b border-zinc-800/50">
            <span className="text-zinc-400">TVL</span>
            <span className="text-white font-medium">${tvl}</span>
          </div>
        </div>

        <div className="flex gap-3">
          <button 
            onClick={onDeposit}
            className="flex-1 bg-blue-600 hover:bg-blue-500 text-white font-semibold py-3 px-4 rounded-xl transition-colors shadow-lg shadow-blue-500/20"
          >
            Deposit
          </button>
          <button 
            onClick={onWithdraw}
            className="flex-1 bg-zinc-800 hover:bg-zinc-700 text-white font-semibold py-3 px-4 rounded-xl transition-colors"
          >
            Withdraw
          </button>
        </div>
      </div>
    </div>
  );
};
