import React, { createContext, useContext, useState } from 'react';
import { useFinancas } from './FinancasContext';

export interface TransacaoCaixinha {
  id: string;
  descricao: string;
  valor: number;
  tipo: 'entrada' | 'retirada';
  data: string;
}

export interface Caixinha {
  id: string;
  nome: string;
  objetivoValor: number;
  valorGuardado: number;
  observacoes: string;
  transacoes: TransacaoCaixinha[];
}

interface CofrinhoContextData {
  caixinhas: Caixinha[];
  adicionarCaixinha: (nome: string, objetivoValor: number, observacoes: string) => void;
  movimentarCaixinha: (
    caixinhaId: string,
    valor: number,
    tipo: 'entrada' | 'retirada',
    descricao?: string
  ) => boolean;
}

const CofrinhoContext = createContext<CofrinhoContextData>({} as CofrinhoContextData);

export function CofrinhoProvider({ children }: { children: React.ReactNode }) {
  const [caixinhas, setCaixinhas] = useState<Caixinha[]>([]);
  const { adicionarTransacao, adicionarCategoria } = useFinancas();

  function adicionarCaixinha(nome: string, objetivoValor: number, observacoes: string) {
    const nomeLimpo = nome.trim();
    const nova: Caixinha = {
      id: String(Date.now()),
      nome: nomeLimpo,
      objetivoValor,
      valorGuardado: 0,
      observacoes,
      transacoes: [],
    };
    setCaixinhas((prev) => [nova, ...prev]);

    // Já cria a categoria com o nome da caixinha para aparecer no filtro do Extrato
    adicionarCategoria(nomeLimpo);
  }

  function movimentarCaixinha(
    caixinhaId: string,
    valor: number,
    tipo: 'entrada' | 'retirada',
    descricao?: string
  ): boolean {
    const alvo = caixinhas.find((c) => c.id === caixinhaId);
    if (!alvo || valor <= 0) return false;

    if (tipo === 'retirada' && valor > alvo.valorGuardado) {
      return false;
    }

    const hoje = new Date().toLocaleDateString('pt-BR', {
      day: '2-digit',
      month: 'long',
    });

    const descricaoFinal =
      descricao?.trim() ||
      (tipo === 'entrada'
        ? `Guardado em ${alvo.nome}`
        : `Resgatado de ${alvo.nome}`);

    const novaTransacao: TransacaoCaixinha = {
      id: String(Date.now()),
      descricao: descricaoFinal,
      valor,
      tipo,
      data: hoje,
    };

    setCaixinhas((prev) =>
      prev.map((c) => {
        if (c.id !== caixinhaId) return c;
        const novoSaldo =
          tipo === 'entrada' ? c.valorGuardado + valor : c.valorGuardado - valor;
        return {
          ...c,
          valorGuardado: novoSaldo,
          transacoes: [novaTransacao, ...c.transacoes],
        };
      })
    );

    // Registra também no Extrato Geral (FinancasContext) com a categoria sendo o nome da caixinha:
    // Guardar na caixinha = Saída do saldo livre | Retirar da caixinha = Entrada no saldo livre
    const tipoNoExtrato = tipo === 'entrada' ? 'saida' : 'entrada';
    adicionarTransacao(tipoNoExtrato, descricaoFinal, valor, alvo.nome);

    return true;
  }

  return (
    <CofrinhoContext.Provider
      value={{ caixinhas, adicionarCaixinha, movimentarCaixinha }}
    >
      {children}
    </CofrinhoContext.Provider>
  );
}

export function useCofrinho() {
  return useContext(CofrinhoContext);
}