# AECS v0.1.0 — Pilot Release Notes

**Data:** 2026-12-21
**SHA candidato:** c35e47d (main)
**Classificação:** Piloto — uso interno e avaliação controlada

---

## O que é o AECS

O AECS (Agentic Engineering Control System) é um plano de controle para engenharia de software com agentes de IA. Ele transforma uma solicitação em um contrato explícito, executa um agente em ambiente isolado, verifica o resultado com ferramentas determinísticas e classifica a mudança como Verified, Rejected ou HumanReviewRequired.

**Princípio:** *Probabilistic Discovery. Deterministic Enforcement.*

## Funcionalidades incluídas nesta versão

### Contratos e classificação
- Contratos de tarefa em YAML (`aecs.task-contract/v1`) com schema estrito e fingerprint SHA-256
- Classificação de risco R0–R4 com seleção de modelo por nível
- Limites de tokens, custo, duração, tentativas e arquivos alterados

### Execução controlada
- Isolamento em worktrees Git descartáveis
- Sandbox Docker com política de capabilities
- Pipeline staged: preflight da baseline → agente → verificação → decisão
- Context Compiler com grafo Roslyn/MSBuild e seleção ranqueada
- Suporte a Ollama local e providers OpenAI-compatible (Cloud fallback)

### Verificação determinística
- Build e testes da baseline e do candidato
- Verificadores semânticos EB001–EB005 via diff de grafos Roslyn
- Critérios de aceite vinculados a verificadores ou testes filtrados
- Gates independentes para unitários, integração e aceite

### Evidência e integridade
- Evidência autenticada com envelope assinado (RSA + SHA-256)
- Stores: JSON local ou PostgreSQL
- Grafo de evidência com projeção e replay
- RepositorySnapshot versionado e endereçado por conteúdo
- CSharpSymbolGraph versionado

### Observabilidade
- Adaptive Controller em modo shadow (observa, não altera)
- Alertas proativos calibrados por política
- Histórico durável de execuções no Jarvis
- Registro histórico de decisões versionadas (EB005)

### Experiment Harness
- Datasets versionados com protocolo A/B pré-registrado
- Execução em lote com métricas (taxa de verificação, CPVC)
- Checkpoints, resume sem duplicação, relatórios estruturados

### CLI e Jarvis
- `aecs run <contract>` — execução única
- `aecs experiment <dataset>` — execução em lote
- Modo Jarvis interativo (REPL)
- Fluxo de revisão e promoção controlada

### Extensão VS Code
- Cliente autenticado para o protocolo AECS

## Matriz de suporte

| Componente | Versão |
|---|---|
| Projetos AECS | net8.0 |
| SDK de build | .NET 9.x (via global.json) |
| Runtime | .NET 8.x |
| Sandbox Docker | SDK .NET 9, imagem fixada por digest |
| PostgreSQL (opcional) | 17.x |
| Ollama (opcional) | qualquer versão estável |

**Atenção:** .NET 8 LTS e .NET 9 STS encerraram suporte em 2026-11-10. A migração para .NET 10 LTS é obrigatória e está planejada. Esta versão piloto ainda opera na matriz net8.0 + SDK 9.

## Limitações conhecidas

- **Linguagem suportada:** somente C#/.NET com soluções/projetos MSBuild. Outras linguagens não possuem verificadores semânticos.
- **Modelos locais:** dependem de Ollama instalado e modelos baixados pelo usuário.
- **Cloud fallback:** opt-in, requer chave de API do provider. Nenhum segredo é incluído no pacote.
- **Escopo da promessa:** o AECS executa tarefas de programação com limites explícitos e verificação. Economia comprovada, suporte geral a linguagens e melhoria adaptativa **não fazem parte da promessa desta versão**.
- **Adaptive Controller:** opera somente em shadow mode; não altera seleção de modelo, contexto ou orçamento.
- **PostgreSQL:** opcional; o store JSON local é suficiente para piloto.
- **Sem interface gráfica:** a interação é via CLI/Jarvis e VS Code extension.

## Incompatibilidades

- Não há versão anterior publicada; esta é a primeira release.
- Evidências e configurações locais do `.env` não possuem migração automática (primeira versão).

## Instruções de instalação

Consulte o [Quickstart Guide](docs/QUICKSTART.md).

## Instruções de atualização/rollback

Como esta é a primeira versão, não há procedimento de atualização. Para reverter, remova o diretório do pacote.

## Bugs e feedback

Use o template em `.github/ISSUE_TEMPLATE/bug_report.md` ou abra uma issue em:
https://github.com/Fernandorsoul/AECS_FUNDA-O-TECNICA/issues

Dados mínimos para um bug report:
- Versão (`aecs --version` ou SHA)
- Saída de `dotnet --info`
- Contrato de tarefa utilizado (redigir segredos)
- Saída completa do CLI com `--verbosity detailed`
- Logs do Docker, se sandbox estava ativo
