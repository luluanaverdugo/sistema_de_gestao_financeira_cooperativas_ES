import React, { createContext, useContext, useState } from 'react';

export interface TransacaoFinanceira {
  id: string;
  tipo: 'entrada' | 'saida';
  descricao: string;
  valor: number;
  categoria?: string;
  data: string;
}

export interface AlvoGasto {
  id: string;
  categoria: string;
  limite: number;
}

interface FinancasContextData {
  transacoes: TransacaoFinanceira[];
  categorias: string[];
  alvosGastos: AlvoGasto[];
  adicionarTransacao: (
    tipo: 'entrada' | 'saida',
    descricao: string,
    valor: number,
    categoria?: string
  ) => void;
  adicionarCategoria: (nome: string) => void;
  adicionarAlvoGasto: (categoria: string, limite: number) => void;
  removerAlvoGasto: (id: string) => void;
}

const FinancasContext = createContext<FinancasContextData>({} as FinancasContextData);

export function FinancasProvider({ children }: { children: React.ReactNode }) {
  const [transacoes, setTransacoes] = useState<TransacaoFinanceira[]>([]);
  const [categorias, setCategorias] = useState<string[]>([]);
  const [alvosGastos, setAlvosGastos] = useState<AlvoGasto[]>([]);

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

  function adicionarAlvoGasto(categoria: string, limite: number) {
    const catLimpa = categoria.trim();
    if (!catLimpa || limite <= 0) return;

    adicionarCategoria(catLimpa);

    const limiteExato = Math.round(limite * 100) / 100;

    setAlvosGastos((prev) => {
      const existente = prev.find(
        (a) => a.categoria.toLowerCase() === catLimpa.toLowerCase()
      );
      if (existente) {
        return prev.map((a) =>
          a.id === existente.id ? { ...a, limite: limiteExato } : a
        );
      }
      return [
        {
          id: String(Date.now()),
          categoria: catLimpa,
          limite: limiteExato,
        },
        ...prev,
      ];
    });
  }

  function removerAlvoGasto(id: string) {
    setAlvosGastos((prev) => prev.filter((a) => a.id !== id));
  }

  return (
    <FinancasContext.Provider
      value={{
        transacoes,
        categorias,
        alvosGastos,
        adicionarTransacao,
        adicionarCategoria,
        adicionarAlvoGasto,
        removerAlvoGasto,
      }}
    >
      {children}
    </FinancasContext.Provider>
  );
}

export function useFinancas() {
  return useContext(FinancasContext);
}