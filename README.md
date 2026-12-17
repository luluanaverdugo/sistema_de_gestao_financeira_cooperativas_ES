# ContaAki — Gestão e Educação Financeira Pessoal

Aplicativo mobile de gestão financeira pessoal desenvolvido com **React Native** e **Expo Router**, projetado para oferecer uma experiência simples, acessível e visualmente intuitiva para jovens, adultos e idosos acompanharem suas entradas, saídas, metas de gastos (alvos) e reservas financeiras (cofrinho/caixinhas).

> Projeto Integrador da disciplina de **Engenharia de Software** — Bacharelado em Engenharia da Computação, **Instituto Federal do Rio de Janeiro (IFRJ) - Campus Niterói** (Semestre 2026.2).

---

## 📋 Sobre o Projeto

O **ContaAki** resolve o problema do controle financeiro feito por meio de anotações dispersas ou planilhas complexas, oferecendo uma visão consolidada e acessível das finanças pessoais diretamente no celular.

### Principais Funcionalidades Implementadas
- **Fluxo de Entrada e Autenticação:** Telas iniciais, estado de carregamento animado e login.
- **Dashboard Inicial (`home`):**
  - Atalhos rápidos para **Entradas**, **Saídas**, **Objetivos (Alvos)** e **Extrato Total**.
  - **Resumo Mensal dinâmico**, calculando automaticamente o total recebido, total gasto, valor guardado nas caixinhas e saldo atual.
- **Extrato e Categorias Personalizadas (`extrato`):**
  - Seletor suspenso no topo esquerdo para alternar entre **Entrada**, **Saída**, **Total** e **categorias personalizadas**.
  - Cadastro de entradas e saídas com suporte a **valores decimais** (centavos) e criação/reaproveitamento de categorias personalizadas (ex.: *Água*, *Alimentação*).
  - Visão **Total** apenas de leitura (bloqueando adições acidentais na visualização consolidada).
- **Cofrinho / Caixinhas (`cofrinho` e `caixinha-detalhe`):**
  - Criação de caixinhas com objetivo desejado e saldo inicial `R$ 0,00`.
  - Depósitos e retiradas com validação contra saldo negativo e suporte a centavos.
  - Aviso visual e alerta automático ao atingir a meta (`parabens voce atingiu o seu objetivo!!`).
  - Integração automática com o **Extrato** e o **Resumo Mensal**, registrando a movimentação sob uma categoria com o nome da caixinha.
- **Alvos de Gastos (`alvo`):**
  - Definição de limites máximos de gastos por categoria (ex.: *Alimentação*).
  - Soma automática de todas as saídas vinculadas à categoria, com feedback visual e textual acessível (**RNF11**):
    - **Abaixo/no limite (verde):** *"Parabéns! Você está abaixo do seu limite esperado!"*
    - **Acima do limite (vermelho):** *"O seu limite está acima do esperado!"*
  - Cálculo dinâmico de pontuação baseado na quantidade de alvos dentro do limite.

---

## 🛠️ Tecnologias Utilizadas

### Front-end (Mobile)
- [React Native](https://reactnative.dev/)
- [Expo](https://expo.dev/) / **Expo Router** (navegação baseada em arquivos)
- **TypeScript**
- **React Context API** (`FinancasContext` e `CofrinhoContext`) para gerenciamento de estado global
- [Lucide React Native](https://lucide.dev/) (ícones)

### Back-end & Banco de Dados (Arquitetura do Projeto)
- **Node.js + TypeScript** (API RESTful em camadas)
- **Prisma ORM**
- **PostgreSQL** (integridade referencial e tipos monetários `NUMERIC(12,2)`)
- **JWT + bcrypt** (autenticação e segurança)

---

## 📂 Estrutura do Projeto

```text
contaki-app/
├── assets/
│   └── images/
│       ├── logo-contaki.png
│       └── perfil_contaki.jpg
└── src/
    ├── app/
    │   ├── _layout.tsx           # Configuração de rotas (Stack) e Providers globais
    │   ├── index.tsx             # Tela inicial de entrada
    │   ├── carregamento.tsx      # Tela de transição / loading
    │   ├── login.tsx             # Tela de autenticação
    │   ├── home.tsx              # Dashboard principal e resumo mensal
    │   ├── extrato.tsx           # Extrato unificado, entradas, saídas e categorias
    │   ├── alvo.tsx              # Gestão de alvos/limites de gastos por categoria
    │   ├── cofrinho.tsx          # Criação e listagem de caixinhas
    │   └── caixinha-detalhe.tsx  # Histórico, depósito e retirada de uma caixinha
    └── context/
        ├── FinancasContext.tsx   # Estado global de transações, categorias e alvos
        └── CofrinhoContext.tsx   # Estado global de caixinhas integrado ao extrato
