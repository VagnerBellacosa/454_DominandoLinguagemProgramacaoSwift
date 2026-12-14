# Swift Enterprise Banking Academy

Projeto independente de Vagner Renato Bellacosa — Bellacosa Mainframe, inspirado no Santander Bootcamp 2023 Mobile iOS com Swift da DIO. Simulador educacional sem dinheiro real.

## Executar
Instale Swift 5.9 ou posterior. Validado com Swift 6.2.1 em Linux, no modo de linguagem padrão do manifesto 5.9. No Mac, abra Package.swift no Xcode e selecione bank-demo; ou use o terminal:

```bash
swift test
swift run bank-demo
```

## Estrutura
- Sources/BankCore: entidades, contratos, actor bancário, políticas de tarifas, repositório genérico.
- Sources/BankCLI: demonstração sequencial e concorrente.
- Tests/BankCoreTests: 16 testes XCTest.
- docs: laboratório, evidências de execução.

## Regras
Valores em centavos Int64. Contas com saldo não negativo e IDs únicos. Transferência valida ambas as contas e overflow antes de alterar os saldos. O actor protege o estado local; não há await durante a alteração. IDs de transações não vazios são consumidos na primeira tentativa, mesmo rejeitada; repetir o ID rejeita a tentativa e registra auditoria. Use novo ID para nova tentativa corrigida. Batch continua após rejeições; RC 0 ou 4 é informativo, não exit code. Tarifas são demonstrações separadas, não debitadas. A ordem das tarefas concorrentes não é garantida.

## Limites
Estado e histórico em memória, sem persistência, autenticação, rede, criptografia, interface iOS ou integração real com IBM Z. Não é um banco de produção. Não há garantia de idempotência após reinício ou entre instâncias. Não testado em Xcode.

## Referências do curso
- https://github.com/robixnai/fundamentosLinguagemProgramacaoSwift
- https://github.com/robixnai/programacaoOrientadaObjetosSwift
- https://github.com/robixnai/programacaoOrientadaProtocolosSwift
- https://docs.swift.org/swift-book/documentation/the-swift-programming-language/

Implementação própria baseada nos tópicos fornecidos; não é fork dos exemplos do professor.
