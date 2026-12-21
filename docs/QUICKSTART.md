# AECS — Quickstart Guide

> Primeiros passos para executar o AECS v0.1.0 (pilot).

## Pré-requisitos

| Requisito | Versão mínima | Verificação |
|---|---|---|
| .NET SDK | 9.0.x | `dotnet --version` |
| .NET Runtime | 8.0.x | `dotnet --list-runtimes` |
| Git | 2.30+ | `git --version` |
| Docker (opcional) | 24.x+ | `docker --version` |
| Ollama (opcional) | qualquer estável | `ollama --version` |

## 1. Obter o AECS

### Opção A: Pacote self-contained (recomendado para piloto)

Baixe o pacote `aecs-0.1.0-win-x64/` da release e extraia-o. O executável `aecs.exe` já inclui o runtime.

```powershell
# Testar a instalação
.\aecs.exe --version
```

### Opção B: Clonar e compilar

```powershell
git clone https://github.com/Fernandorsoul/AECS_FUNDA-O-TECNICA.git AECS
cd AECS
dotnet build AECS.sln
dotnet test tests/AECS.UnitTests/AECS.UnitTests.csproj
```

## 2. Configurar o provider

Copie o arquivo de exemplo e configure a chave de API:

```powershell
copy .env.example .env
# Edite .env com seu provider preferido
```

### Provider local (Ollama)

```env
AECS_AGENT_MODE=local
OLLAMA_BASE_URL=http://localhost:11434
```

Certifique-se de ter um modelo compatível:
```powershell
ollama pull llama3.1:8b
```

### Provider cloud (Groq, OpenAI, etc.)

```env
OPENAI_API_KEY=sua-chave-aqui
OPENAI_MODEL=llama-3.1-8b-instant
OPENAI_BASE_URL=https://api.groq.com/openai/v1
```

Consulte `.env.example` para a lista completa de providers suportados (Groq, Gemini, Together AI, Cerebras, SambaNova, OpenAI).

## 3. Preparar um repositório

O AECS exige um repositório Git limpo (sem alterações pendentes):

```powershell
cd seu-projeto-csharp
git status  # deve estar limpo
```

## 4. Criar um contrato de tarefa

Crie um arquivo `task.yaml`:

```yaml
schemaVersion: "aecs.task-contract/v1"
title: "Fix null check in CustomerService"
description: "Add null validation for the customer parameter in GetCustomer method"
risk: R1
scope:
  allowedPaths:
    - "src/Services/CustomerService.cs"
    - "tests/Services/CustomerServiceTests.cs"
execution:
  target: "MyProject.sln"
  model: "llama3.1:8b"
  budget:
    maxTokens: 8000
    maxCostUsd: 0.00
    maxDurationSeconds: 120
    maxRetries: 2
    maxFilesChanged: 2
```

Consulte `docs/task-contract.md` para o schema completo e os exemplos em `tasks/`.

## 5. Executar

```powershell
aecs run task.yaml --repository C:\caminho\para\seu-projeto
```

O AECS vai:
1. Validar o contrato e classificar o risco
2. Capturar o estado do repositório (snapshot + grafo de símbolos)
3. Verificar build e testes da baseline
4. Criar um worktree isolado e chamar o agente
5. Verificar a mudança (build, testes, escopo, orçamento, semântica)
6. Produzir evidência assinada e uma decisão

Resultados possíveis:
- **Verified** — a mudança passou em todos os gates obrigatórios
- **Rejected** — pelo menos um gate falhou (veja a evidência)
- **HumanReviewRequired** — o risco exige revisão humana antes de promover

## 6. Revisar e promover

Após uma execução bem-sucedida, revise a evidência e, se aprovada, promova a mudança:

```powershell
# No modo Jarvis (interativo)
aecs
aecs> review last
aecs> promote last --confirm
```

A promoção aplica o patch ao checkout original de forma atômica.

## 7. Executar experimentos

Para rodar um dataset com múltiplas tarefas:

```powershell
aecs experiment experiments/context-compiler-h1/dataset.local-low-hardware.json
```

## Diagnóstico de problemas

| Problema | Verificação |
|---|---|
| `dotnet` não encontrado | Instale o SDK 9.x e o runtime 8.x; adicione ao PATH |
| Working tree suja | `git stash` ou `git commit` as alterações pendentes |
| Ollama não responde | Verifique `ollama serve` e `OLLAMA_BASE_URL` |
| Docker não disponível | Sandbox é opcional; sem Docker, o AECS executa diretamente |
| Build da baseline falha | O projeto alvo deve compilar antes de usar o AECS |
| Timeout | Aumente `maxDurationSeconds` no contrato |

## Próximos passos

- Leia `docs/architecture.md` para entender o fluxo completo
- Explore os ADRs em `docs/adr/` para decisões de arquitetura
- Veja `docs/task-contract.md` para opções avançadas de contrato
- Configure o store PostgreSQL para evidência persistente (veja `docs/postgresql-evidence-store.md`)
