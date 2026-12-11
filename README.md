# Artune – Colors Within

App para iPad do Swift Student Challenge: desenhe e ouça seu desenho virar música.

Abra `Artune.xcodeproj` no Xcode 16 ou mais novo e rode num iPad (ou simulador) em paisagem.

## Fluxo
1. Diálogo inicial → seta.
2. A mãozinha toca no lápis: toque no lápis para liberar o desenho.
3. Fase 01: a cada traço o lápis troca de cor, e cada cor tem uma voz.
   Fase 02: escolha o instrumento na paleta (você ouve uma prévia).
4. Play → diálogo → seta → a varinha atravessa a folha tocando.
   Durante a música: pausar/continuar, continuar (desativado até a música acabar) e retry.
5. Continuar → mensagem final → seta → próxima fase.

## Cores e instrumentos
| Fase | Cor | Instrumento |
|---|---|---|
| 01 | Verde / Azul | Violão (azul uma oitava acima) |
| 01 | Roxo / Lilás | Marimba (lilás uma oitava acima) |
| 01 | Laranja / Amarelo | Caixinha de música (amarelo uma oitava acima) |
| 02 | Azul | Piano |
| 02 | Laranja | Trompete |
| 02 | Rosa | Violino |
| 02 | Verde | Violão |

## Onde mexer
- Textos, cores e instrumentos de cada fase: `Artune/Phase/PhaseConfig.swift`
- Fontes: `Artune/UI/Theme.swift` (Alkatra em `Artune/Resources/Fonts`, declarada no `Artune/Info.plist`, licença OFL; Chalkboard SE já vem no iPad)
- Posições (coordenadas do Figma, 1366 x 1024): `Artune/UI/Layout.swift`
- Regras desenho → música: `Artune/Music/MelodyMapper.swift`
- Timbre dos instrumentos: `Artune/Music/Synth.swift`

## Som
Todos os instrumentos são sintetizados em código, sem arquivos de áudio.

## Créditos
Fonte Alkatra © The Alkatra Project Authors, SIL Open Font License 1.1.
