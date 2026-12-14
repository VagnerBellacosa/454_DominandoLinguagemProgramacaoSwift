# Campanha de aprendizagem

1. Fundamentos: altere os valores iniciais e observe inferência de tipos; calcule os saldos esperados em centavos.
2. Optionals: cadastre email de Alice e imprima usando `email?.count` e `??`.
3. Coleções: liste IDs de contas, filtre auditorias rejeitadas e conte IDs únicos usando Set. Compare com OCCURS e KSDS.
4. POO: crie uma subclasse CorporatePlan com tarifa 2500; demonstre override via array [Plan]. Crie duas funções format com parâmetros de tipos diferentes para demonstrar overload.
5. POP: crie CorporateFee conformando FeePolicy; compare implementação padrão com a personalizada. Acrescente protocolo de limite diário e componha os contratos.
6. Generics: use Repository<String, Account> para gravar e consultar snapshots; não o confunda com persistência real.
7. Erros: crie testes de saque negativo, conta duplicada e overflow em depósito. Explique guard, throw, do/catch.
8. Concorrência: aumente os depósitos concorrentes para 1000, calcule saldo final, repita testes. Não dependa da ordem do TaskGroup. Compare actor com GCD e explique isolamento versus paralelismo.
9. Auditoria: agrupe eventos por error, conte rejeições e gere um relatório por lote. Compare RC com JCL, sem alegar equivalência operacional.
10. Evolução: adicione persistência transacional, XCTest adicional, SwiftUI e uma API simulada antes de pensar em z/OS Connect.

## Entrega
Execute swift test e swift run bank-demo, capture o console, personalize README, crie repositório vazio no GitHub, publique código e evidências, entregue URL na DIO. Não publique credenciais ou dados pessoais reais.
