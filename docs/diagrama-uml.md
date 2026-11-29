# Diagrama de Classes UML — Projeto Caixa (POO)

Este diagrama representa a arquitetura orientada a objetos implementada no backend do sistema **Caixa**, destacando os pilares de **Abstração**, **Encapsulamento**, **Herança**, **Polimorfismo** e **Inversão de Dependência**.

```mermaid
classDiagram
    %% ===== Value Objects (Encapsulamento) =====
    class Dinheiro {
        -number centavos
        +ZERO$ Dinheiro
        +deReais(valor: number)$ Dinheiro
        +deCentavos(centavos: number)$ Dinheiro
        +somar(outro: Dinheiro) Dinheiro
        +subtrair(outro: Dinheiro) Dinheiro
        +multiplicar(fator: number) Dinheiro
        +emReais() number
        +formatar() string
        +menorQue(outro: Dinheiro) boolean
        +ehNegativo() boolean
    }

    class Vencimento {
        -Date data
        +deISO(dataISO: string)$ Vencimento
        +deDate(data: Date)$ Vencimento
        +formatarISO() string
        +estaVencido(emData?: Date) boolean
        +diasAte(emData?: Date) number
        +adicionarDias(dias: number) Vencimento
        +adicionarMeses(meses: number) Vencimento
    }

    %% ===== Hierarquia de Contas Bancárias (Abstração, Herança e Polimorfismo) =====
    class ContaBancaria {
        <<abstract>>
        +number id
        +string nome
        #Dinheiro saldo
        +getSaldo() number
        +getSaldoDinheiro() Dinheiro
        +creditar(quantia: Dinheiro) void
        +debitar(quantia: Dinheiro) void
        +aplicar(lancamento: Lancamento, dataOperacao: Date)* void
    }

    class ContaCorrente {
        +aplicar(lancamento: Lancamento, dataOperacao: Date) void
    }

    class ContaPoupanca {
        -number diaAniversario
        -number taxaRendimento
        +aplicar(lancamento: Lancamento, dataOperacao: Date) void
        +render(dataAtual: Date) Dinheiro
    }

    class CartaoCredito {
        -Dinheiro limite
        -Dinheiro faturaAtual
        -Dinheiro cashbackAcumulado
        -number taxaCashback
        +aplicar(lancamento: Lancamento, dataOperacao: Date) void
        +resgatarCashback(paraConta: ContaBancaria) Dinheiro
    }

    ContaBancaria <|-- ContaCorrente
    ContaBancaria <|-- ContaPoupanca
    ContaBancaria <|-- CartaoCredito
    ContaBancaria *-- Dinheiro

    %% ===== Hierarquia de Lançamentos (Interface + Polimorfismo) =====
    class Lancamento {
        <<interface>>
        +Tipo tipo
        +string descricao
        +Dinheiro valor
        +Vencimento vencimento
        +valorAtualizado(hoje: Date) Dinheiro
        +efeitoNoSaldo(hoje: Date) Dinheiro
    }

    class Receita {
        +valorAtualizado() Dinheiro
        +efeitoNoSaldo() Dinheiro
    }

    class Despesa {
        +valorAtualizado() Dinheiro
        +efeitoNoSaldo() Dinheiro
    }

    class Boleto {
        +valorAtualizado(hoje: Date) Dinheiro
        +efeitoNoSaldo(hoje: Date) Dinheiro
    }

    Lancamento <|.. Receita
    Lancamento <|.. Despesa
    Lancamento <|.. Boleto
    Lancamento *-- Dinheiro
    Lancamento *-- Vencimento

    %% ===== Exportadores de Relatório (Interface + Polimorfismo) =====
    class ExportadorRelatorio {
        <<interface>>
        +exportar(dados: DadosRelatorioMes) ConteudoExportado
    }

    class ExportadorCsv {
        +exportar(dados: DadosRelatorioMes) ConteudoExportado
    }

    class ExportadorJson {
        +exportar(dados: DadosRelatorioMes) ConteudoExportado
    }

    ExportadorRelatorio <|.. ExportadorCsv
    ExportadorRelatorio <|.. ExportadorJson

    %% ===== Serviço e Repositório (Inversão de Dependência) =====
    class FinanceiroRepository {
        <<interface>>
        +listarContas(usuarioId: number) Promise~ContaData[]~
        +criarConta(...) Promise~number~
        +listarLancamentos(usuarioId: number) Promise~LancamentoData[]~
        +efetivarPagamento(...) Promise~void~
    }

    class PrismaFinanceiroRepository {
        +listarContas(usuarioId: number) Promise~ContaData[]~
        +criarConta(...) Promise~number~
        +listarLancamentos(usuarioId: number) Promise~LancamentoData[]~
        +efetivarPagamento(...) Promise~void~
    }

    class GestorFinanceiro {
        -FinanceiroRepository repo
        +listar(uid: number) Promise~LancamentoView[]~
        +criar(...) Promise~number[]~
        +mover(uid: number, id: number, etapa: Etapa) Promise~void~
        +resumo(uid: number) Promise~object~
        +relatorio(uid: number, mes: string) Promise~object~
    }

    FinanceiroRepository <|.. PrismaFinanceiroRepository
    GestorFinanceiro --> FinanceiroRepository : depende de
    GestorFinanceiro ..> ContaBancaria : utiliza
    GestorFinanceiro ..> Lancamento : utiliza
```
