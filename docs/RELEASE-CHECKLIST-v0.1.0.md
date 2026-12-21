# Checklist Go/No-Go — AECS v0.1.0 Pilot

**Data de revisão:** ____-__-__
**Responsável:** ________________
**SHA candidato:** c35e47d

---

## Pré-requisitos (todos obrigatórios)

- [ ] CI completo verde no SHA candidato
- [ ] 340/340 testes unitários passando
- [ ] Testes de integração passando (exceto os que dependem de Docker/PostgreSQL local)
- [ ] Nenhum defeito crítico ou alto aberto nos fluxos de escopo, orçamento, integridade e promoção
- [ ] Issues de dependência (#95–#99, #101) fechadas

## Pacote e distribuição

- [ ] Script `scripts/publish_release.ps1` gera pacote self-contained sem erros
- [ ] `CHECKSUMS-SHA256.txt` gerado e verificado
- [ ] `MANIFEST.json` com SHA, versão, data e tamanho
- [ ] Pacote não contém segredos, chaves privadas ou conteúdo sem licença
- [ ] `.env.example` incluído no pacote (sem valores reais)
- [ ] Executável `aecs.exe` responde a `--version` com `0.1.0`

## Documentação

- [ ] `README.md` atualizado com estado atual
- [ ] `docs/QUICKSTART.md` testado: instalação → configuração → primeira execução
- [ ] `RELEASE-NOTES-v0.1.0.md` completo (funcionalidades, limitações, instruções)
- [ ] `docs/task-contract.md` com exemplos validados
- [ ] `docs/architecture.md` reflete o fluxo implementado
- [ ] ADRs atualizados e sem conflitos com o estado do código

## Demonstração

- [ ] Cenário 1: Execução com sucesso (Verified) — contrato simples, baseline limpa
- [ ] Cenário 2: Rejeição por falha de teste — agente produz código que falha
- [ ] Cenário 3: Violação de escopo — agente tenta alterar arquivo fora do escopo
- [ ] Os três cenários reproduzíveis a partir do pacote final

## Integridade e segurança

- [ ] Evidência assinada verificável com chave pública incluída
- [ ] Chave privada excluída do pacote
- [ ] Repositório verificado: nenhum segredo no histórico Git
- [ ] Pacote final gerado a partir do SHA congelado

## Instalação e primeira execução

- [ ] Testado em máquina limpa (sem ambiente de desenvolvimento do AECS)
- [ ] Pré-requisitos documentados e verificáveis
- [ ] Mensagens de erro claras quando pré-requisitos estão ausentes
- [ ] `.env.example` suficiente para configurar provider

## Feedback e suporte

- [ ] Template de bug report disponível (`.github/ISSUE_TEMPLATE/bug_report.md`)
- [ ] Canal de feedback definido (GitHub Issues)
- [ ] Dados mínimos para bug report documentados
- [ ] Responsável pela triagem definido: ________________

## Piloto real (P1 — não bloqueia release, mas alimenta aceite)

- [ ] #100: 10 tarefas reais executadas e revisadas
- [ ] Resultado do piloto anexado à issue #102

## H1 pré-registrado (P0 — bloqueia conclusão da entrega #94)

- [ ] #72: Experimento H1 executado com provider real
- [ ] 60 checkpoints + evidências publicados
- [ ] Conclusão H1 (Maintain/Adjust/Abandon) em `docs/validation/`

---

## Decisão

| Critério | Status |
|---|---|
| Pré-requisitos | ⬜ Go / ⬜ No-Go |
| Pacote e distribuição | ⬜ Go / ⬜ No-Go |
| Documentação | ⬜ Go / ⬜ No-Go |
| Demonstração | ⬜ Go / ⬜ No-Go |
| Integridade e segurança | ⬜ Go / ⬜ No-Go |
| Instalação limpa | ⬜ Go / ⬜ No-Go |
| Feedback e suporte | ⬜ Go / ⬜ No-Go |

**Decisão final:** ⬜ **GO** / ⬜ **NO-GO**

**Responsável:** ________________
**Data:** ____-__-__
**Observações:**
