import { Stack } from 'expo-router';
import { CofrinhoProvider } from '../context/CofrinhoContext';
import { FinancasProvider } from '../context/FinancasContext';

export default function RootLayout() {
  return (
    <FinancasProvider>
      <CofrinhoProvider>
        <Stack screenOptions={{ headerShown: false }}>
          <Stack.Screen name="index" />
          <Stack.Screen name="carregamento" />
          <Stack.Screen name="login" />
          <Stack.Screen name="home" />
          <Stack.Screen name="cofrinho" />
          <Stack.Screen name="caixinha-detalhe" />
          <Stack.Screen name="extrato" />
          <Stack.Screen name="alvo" />
        </Stack>
      </CofrinhoProvider>
    </FinancasProvider>
  );
}