import React, { createContext, useContext, useState } from 'react';

export interface TransacaoFinanceira {
  id: string;
  tipo: 'entrada' | 'saida';
  descricao: string;
  valor: number;
  categoria?: string;
  data: string;
}

interface FinancasContextData {
  transacoes: TransacaoFinanceira[];
  categorias: string[];
  adicionarTransacao: (
    tipo: 'entrada' | 'saida',
    descricao: string,
    valor: number,
    categoria?: string
  ) => void;
  adicionarCategoria: (nome: string) => void;
}

const FinancasContext = createContext<FinancasContextData>({} as FinancasContextData);

export function FinancasProvider({ children }: { children: React.ReactNode }) {
  const [transacoes, setTransacoes] = useState<TransacaoFinanceira[]>([]);
  const [categorias, setCategorias] = useState<string[]>([]);

  function adicionarCategoria(nome: string) {
    const limpa = nome.trim();
    if (!limpa) return;

    const jaExiste = categorias.some(
      (cat) => cat.toLowerCase() === limpa.toLowerCase()
    );
    if (!jaExiste) {
      setCategorias((prev) => [...prev, limpa]);
    }
  }

  function adicionarTransacao(
    tipo: 'entrada' | 'saida',
    descricao: string,
    valor: number,
    categoria?: string
  ) {
    const catLimpa = categoria?.trim() || undefined;
    if (catLimpa) {
      adicionarCategoria(catLimpa);
    }

    const hoje = new Date().toLocaleDateString('pt-BR', {
      day: '2-digit',
      month: 'long',
    });

    const nova: TransacaoFinanceira = {
      id: String(Date.now()),
      tipo,
      descricao:
        descricao.trim() ||
        (tipo === 'entrada' ? 'Entrada registrada' : 'Saída registrada'),
      valor: Math.round(valor * 100) / 100,
      categoria: catLimpa,
      data: hoje,
    };

    setTransacoes((prev) => [nova, ...prev]);
  }

  return (
    <FinancasContext.Provider
      value={{
        transacoes,
        categorias,
        adicionarTransacao,
        adicionarCategoria,
      }}
    >
      {children}
    </FinancasContext.Provider>
  );
}

export function useFinancas() {
  return useContext(FinancasContext);
}