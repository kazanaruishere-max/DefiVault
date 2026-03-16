'use client';

import { VaultCard } from '@/components/VaultCard';

export default function Home() {
  // Mock data for initial frontend build verification
  const mockVaults = [
    { id: '1', name: 'Aave V3 USDC Yield', symbol: 'dvUSDC', tvl: '1,245,000', apy: 5.2 },
    { id: '2', name: 'Compound v3 ETH', symbol: 'dvETH', tvl: '8,400,000', apy: 3.8 },
    { id: '3', name: 'Curve stable pool', symbol: 'dv3CRV', tvl: '4,100,000', apy: 7.1 },
  ];

  return (
    <div className="w-full">
      {/* Hero Section */}
      <section className="relative overflow-hidden border-b border-zinc-800 bg-zinc-900/50 pt-24 pb-32">
        <div className="absolute inset-0 bg-[url('https://grainy-gradients.vercel.app/noise.svg')] opacity-20 mix-blend-overlay"></div>
        <div className="absolute top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 w-[800px] h-[400px] bg-blue-600/20 blur-[120px] rounded-full point-events-none"></div>
        
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 relative z-10 text-center">
          <h1 className="text-5xl md:text-7xl font-extrabold tracking-tight mb-6">
            Institutional Yield, <br/>
            <span className="text-transparent bg-clip-text bg-gradient-to-r from-blue-400 via-indigo-400 to-purple-400">
              Simplified.
            </span>
          </h1>
          <p className="text-xl md:text-2xl text-zinc-400 max-w-3xl mx-auto mb-10 font-light">
            DeFiVault aggregates the best yields across DeFi protocols into single-click smart vaults. Secure, audited, and non-custodial.
          </p>
          <button className="bg-white text-zinc-950 font-bold text-lg px-8 py-4 rounded-full hover:scale-105 hover:shadow-[0_0_40px_-10px_rgba(255,255,255,0.7)] transition-all duration-300">
            Explore Vaults
          </button>
        </div>
      </section>

      {/* Dashboard Section */}
      <section className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-20">
        <div className="flex justify-between items-end mb-10">
          <div>
            <h2 className="text-3xl font-bold text-white mb-2">Available Vaults</h2>
            <p className="text-zinc-400">Discover and deposit into yield-generating strategies.</p>
          </div>
        </div>

        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
          {mockVaults.map((vault) => (
            <VaultCard
              key={vault.id}
              name={vault.name}
              symbol={vault.symbol}
              tvl={vault.tvl}
              apy={vault.apy}
              onDeposit={() => alert(`Deposit to ${vault.name} clicked`)}
              onWithdraw={() => alert(`Withdraw from ${vault.name} clicked`)}
            />
          ))}
        </div>
      </section>
    </div>
  );
}
