import React from 'react';

export const Footer = () => {
  return (
    <footer className="w-full py-8 border-t border-zinc-800 bg-zinc-950 mt-auto">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 flex flex-col md:flex-row items-center justify-between">
        <div className="text-sm text-zinc-400">
          © {new Date().getFullYear()} DeFiVault. All rights reserved.
        </div>
        <div className="flex gap-4 mt-4 md:mt-0 text-m text-zinc-500">
          <a href="#" className="hover:text-blue-400 transition-colors">Docs</a>
          <a href="#" className="hover:text-blue-400 transition-colors">Twitter</a>
          <a href="#" className="hover:text-blue-400 transition-colors">Discord</a>
        </div>
      </div>
    </footer>
  );
};
