# .assets, telas e assets do Figma

Extraido de **Mobi Code FINAL**, pagina **Prototipo Final** (`KjBcJ6yLFYA5sKf4Pf3ucZ`), em 2026-08-21 11:18.

55 telas, 98 icones, 3 bitmaps, 2 component sets.

Pasta fora do git (`.gitignore`). Para rebaixar tudo:

```bash
python3 scripts/figma-pull.py --refresh   # rebaixa a arvore e os arquivos
python3 scripts/figma-index.py            # so regera este README
```

Token em `~/.config/figma/mobicode.token` ou na variavel `FIGMA_TOKEN`.

## Organizacao

| Pasta | Conteudo |
|---|---|
| `telas/<secao>/` | PNG da tela inteira, na resolucao nativa do design (791 px de largura, o @2x de 395). As secoes sao as mesmas do Figma |
| `_icones/` | SVG de cada icone e vetor. Um arquivo por icone, nao um por tela |
| `_imagens/` | Bitmaps usados como preenchimento (mapas, foto de perfil) |
| `_componentes/` | Component sets exportados inteiros, com todas as variantes |
| `_meta/manifest.json` | Indice que liga tela <-> assets, com o node-id de cada um |
| `_meta/page.json` | Arvore bruta da pagina, cache da API |

Os icones ficam num diretorio unico em vez de repetidos dentro de cada tela: o mesmo
`chevron-right` aparece em dezenas de telas, e duplicatas que so mudavam de escala foram
fundidas (mesma forma em cor diferente continua sendo arquivo separado). A ligacao
tela <-> asset vive no manifesto:

```bash
# o que a tela Home usa
python3 -c "import json;d=json.load(open('.assets/_meta/manifest.json'));[print(*t['assets'],sep=chr(10)) for t in d['telas'] if t['nome']=='Home']"

# em que telas um icone aparece
python3 -c "import json;d=json.load(open('.assets/_meta/manifest.json'));[print(a['arquivo'],a['usado_em']) for a in d['assets'] if 'contactless' in a['arquivo']]"
```

## Telas (55)

### buscar-rota

| Tela | Arquivo | Tamanho | Assets | node-id |
|---|---|---|---|---|
| buscar-rota01 | `buscar-rota01.png` | 791x1800 | 19 | `799:3414` |
| buscar-rota03 | `buscar-rota03.png` | 791x1800 | 13 | `814:7303` |
| buscar-rote02 | `buscar-rote02.png` | 791x1921 | 14 | `814:4250` |
| rota-detalhes | `rota-detalhes-2.png` | 791x2080 | 21 | `854:5127` |
| rota-detalhes | `rota-detalhes.png` | 791x2080 | 19 | `829:2611` |
| rota-indo | `rota-indo-2.png` | 791x2205 | 20 | `854:5533` |
| rota-indo | `rota-indo.png` | 791x2360 | 20 | `854:4597` |

### cartao-transporte

| Tela | Arquivo | Tamanho | Assets | node-id |
|---|---|---|---|---|
| aba-cartão-sem-login | `aba-cartao-sem-login.png` | 791x1800 | 10 | `451:1583` |
| aba-cartão | `aba-cartao.png` | 791x1800 | 12 | `160:874` |
| cartão-recarga | `cartao-recarga.png` | 791x1823 | 6 | `482:2043` |
| cartão-usando | `cartao-usando.png` | 791x1823 | 3 | `405:1533` |
| histórico | `historico.png` | 791x1800 | 11 | `512:1290` |
| popup NFC | `popup-nfc.png` | 635x452 | 0 | `405:1491` |
| popup pagamento | `popup-pagamento.png` | 635x415 | 1 | `508:1994` |
| renovar-passe 01 | `renovar-passe-01.png` | 791x1800 | 5 | `854:7302` |
| renovar-passe 02 | `renovar-passe-02.png` | 791x1892 | 7 | `854:7209` |
| renovar-passe 03 | `renovar-passe-03.png` | 791x2652 | 4 | `854:7232` |
| renovar-passe 04 | `renovar-passe-04.png` | 791x1800 | 6 | `854:7287` |
| renovar-passe 06 | `renovar-passe-06.png` | 791x1800 | 6 | `854:7409` |
| solicitar-passe 01 | `solicitar-passe-01.png` | 791x1892 | 7 | `561:1380` |
| solicitar-passe 02 | `solicitar-passe-02.png` | 791x2510 | 4 | `574:1803` |
| solicitar-passe 03 | `solicitar-passe-03.png` | 727x1800 | 6 | `585:2057` |
| solicitar-passe 04 | `solicitar-passe-04.png` | 791x1800 | 5 | `614:1665` |
| solicitar-passe 05 | `solicitar-passe-05.png` | 791x3116 | 4 | `585:2255` |
| solicitar-passe 06 | `solicitar-passe-06.png` | 791x1800 | 6 | `585:2722` |

### criar-conta

| Tela | Arquivo | Tamanho | Assets | node-id |
|---|---|---|---|---|
| codigo-cel-certio | `codigo-cel-certio.png` | 791x1800 | 3 | `424:1257` |
| codigo-cel-erro | `codigo-cel-erro.png` | 791x1800 | 3 | `86:4265` |
| confirmar-codigo | `confirmar-codigo.png` | 791x1800 | 3 | `86:4252` |
| fazer-cadastro | `fazer-cadastro-2.png` | 791x1800 | 4 | `86:4338` |
| fazer-cadastro | `fazer-cadastro-3.png` | 791x1800 | 2 | `86:4351` |
| fazer-cadastro | `fazer-cadastro-4.png` | 791x2212 | 3 | `93:1325` |
| fazer-cadastro | `fazer-cadastro-5.png` | 791x1800 | 3 | `86:4195` |
| fazer-cadastro | `fazer-cadastro-6.png` | 791x1800 | 3 | `86:4213` |
| fazer-cadastro | `fazer-cadastro-7.png` | 791x1800 | 3 | `86:4226` |
| fazer-cadastro | `fazer-cadastro-8.png` | 791x1800 | 2 | `86:4239` |
| fazer-cadastro | `fazer-cadastro.png` | 791x1800 | 4 | `86:4325` |
| popup pais responsaveis | `popup-pais-responsaveis.png` | 710x436 | 1 | `86:4278` |
| popup sucesso | `popup-sucesso.png` | 635x353 | 1 | `143:851` |

### geral

| Tela | Arquivo | Tamanho | Assets | node-id |
|---|---|---|---|---|
| Home | `home.png` | 791x3109 | 18 | `164:1038` |
| login | `login-2.png` | 791x1800 | 4 | `938:4450` |
| login | `login-3.png` | 791x1800 | 3 | `966:3721` |
| login | `login.png` | 791x1800 | 3 | `86:4105` |
| renovar-passe 05 | `renovar-passe-05.png` | 791x3258 | 4 | `854:7341` |

### linhas

| Tela | Arquivo | Tamanho | Assets | node-id |
|---|---|---|---|---|
| linha-detalhe | `linha-detalhe.png` | 791x1800 | 17 | `718:1981` |
| linhas | `linhas.png` | 791x2073 | 6 | `621:1899` |

### pontos

| Tela | Arquivo | Tamanho | Assets | node-id |
|---|---|---|---|---|
| adicionar-local | `adicionar-local.png` | 791x1823 | 2 | `854:9541` |
| confirmaçao email | `confirmacao-email.png` | 673x508 | 0 | `854:10685` |
| editar-informaçoes | `editar-informacoes-2.png` | 791x1800 | 3 | `854:10292` |
| editar-informaçoes | `editar-informacoes.png` | 791x2128 | 2 | `854:9888` |
| locais-salvos | `locais-salvos.png` | 791x1823 | 6 | `854:9408` |
| perfil | `perfil.png` | 791x2121 | 5 | `854:6331` |
| ponto-detalhe | `ponto-detalhe.png` | 791x1758 | 13 | `761:4479` |
| pontos | `pontos.png` | 791x1823 | 5 | `761:4458` |
| reenvio email | `reenvio-email.png` | 673x432 | 0 | `854:10852` |
| reorganizar-home | `reorganizar-home.png` | 791x1823 | 2 | `854:9102` |

## Component sets

| Arquivo | Nome | node-id |
|---|---|---|
| `_componentes/busca-rota.svg` | Busca-Rota | `814:7225` |
| `_componentes/navbar.svg` | NavBar | `325:1401` |

## Bitmaps

| Arquivo | Telas |
|---|---|
| `_imagens/foto-perfil.jpg` | 2 |
| `_imagens/mapa-linha-detalhe.jpg` | 1 |
| `_imagens/mapa-rota.jpg` | 8 |

## Icones (98)

Ordenados por quantas telas usam cada um.

| Arquivo | Telas | Tamanho no design |
|---|---|---|
| `chevron-right-rounded.svg` | 40 | 48x48 |
| `arrow-circle-left-rounded.svg` | 37 | 66x66 |
| `expand-more-rounded.svg` | 17 | 29x29 |
| `nest-cam-iq-rounded.svg` | 10 | 48x48 |
| `cancel-rounded.svg` | 9 | 64x64 |
| `directions-bus-rounded-2.svg` | 9 | 60x60 |
| `person-rounded.svg` | 9 | 60x60 |
| `rectangle-1-9.svg` | 9 | 100x10 |
| `frame-295.svg` | 8 | 59x214 |
| `frame-296.svg` | 8 | 54x214 |
| `icon-2.svg` | 8 | 52x52 |
| `credit-card-rounded.svg` | 6 | 44x44 |
| `done-rounded.svg` | 6 | 32x32 |
| `rectangle-1.svg` | 6 | 63x6 |
| `star-rounded-2.svg` | 6 | 56x56 |
| `frame-307.svg` | 5 | 21x21 |
| `home-rounded-2.svg` | 5 | 72x72 |
| `home-rounded.svg` | 5 | 60x60 |
| `progress-bars-3.svg` | 5 | 175x6 |
| `business-center-rounded.svg` | 4 | 56x56 |
| `code-2.svg` | 4 | 54x54 |
| `credit-card-rounded-4.svg` | 4 | 72x72 |
| `directions-walk-rounded-2.svg` | 4 | 54x54 |
| `dots-2.svg` | 4 | 8x54 |
| `dots.svg` | 4 | 8x31 |
| `house-rounded-2.svg` | 4 | 56x56 |
| `house-rounded.svg` | 4 | 54x54 |
| `map-markers-3.svg` | 4 | 66x79 |
| `map-markers.svg` | 4 | 34x34 |
| `transfer-within-a-station-rounded.svg` | 4 | 54x54 |
| `calendar-clock-rounded.svg` | 3 | 39x39 |
| `directions-rounded.svg` | 3 | 28x28 |
| `download-rounded.svg` | 3 | 48x48 |
| `filter-list-rounded.svg` | 3 | 39x39 |
| `rectangle-1-2.svg` | 3 | 57x5 |
| `search.svg` | 3 | 40x40 |
| `stop-circle-rounded.svg` | 3 | 28x28 |
| `add-2-rounded.svg` | 2 | 28x28 |
| `add-circle-rounded.svg` | 2 | 72x72 |
| `arrow-left-rounded.svg` | 2 | 37x37 |
| `chevron-left-rounded.svg` | 2 | 48x48 |
| `contactless-rounded.svg` | 2 | 26x26 |
| `directions-bus-rounded-3.svg` | 2 | 64x64 |
| `directions-bus-rounded-4.svg` | 2 | 72x72 |
| `done-rounded-2.svg` | 2 | 49x49 |
| `download-rounded-2.svg` | 2 | 44x44 |
| `edit-rounded.svg` | 2 | 28x28 |
| `frame.svg` | 2 | 229x229 |
| `group-2.svg` | 2 | 239x78 |
| `group-4.svg` | 2 | 22x22 |
| `group.svg` | 2 | 188x63 |
| `history-rounded.svg` | 2 | 48x48 |
| `monetization-on-rounded-2.svg` | 2 | 48x48 |
| `my-location-rounded.svg` | 2 | 52x52 |
| `open-in-new-rounded.svg` | 2 | 48x48 |
| `picture-as-pdf-rounded.svg` | 2 | 44x44 |
| `progress-bars-2.svg` | 2 | 171x6 |
| `radio-2.svg` | 2 | 40x40 |
| `radio.svg` | 2 | 27x27 |
| `rectangle-1-6.svg` | 2 | 72x7 |
| `rectangle-2.svg` | 2 | 3x39 |
| `user-location-2.svg` | 2 | 100x120 |
| `calendar-today-rounded.svg` | 1 | 39x39 |
| `code-3.svg` | 1 | 64x64 |
| `code-4.svg` | 1 | 72x72 |
| `code.svg` | 1 | 34x34 |
| `contactless-rounded-3.svg` | 1 | 107x107 |
| `credit-card-rounded-3.svg` | 1 | 64x64 |
| `directions-bus-rounded.svg` | 1 | 55x55 |
| `directions-walk-rounded.svg` | 1 | 48x48 |
| `do-not-disturb-on-rounded.svg` | 1 | 72x72 |
| `edit-document-rounded.svg` | 1 | 48x48 |
| `error-rounded.svg` | 1 | 49x49 |
| `filter-alt-rounded.svg` | 1 | 39x39 |
| `frame-322.svg` | 1 | 126x52 |
| `group-4-2.svg` | 1 | 24x24 |
| `group-5-2.svg` | 1 | 91x91 |
| `group-5.svg` | 1 | 84x84 |
| `help-rounded.svg` | 1 | 56x56 |
| `icon-3.svg` | 1 | 125x125 |
| `icon-4.svg` | 1 | 150x150 |
| `icon.svg` | 1 | 41x39 |
| `map-markers-2.svg` | 1 | 48x48 |
| `monetization-on-rounded.svg` | 1 | 44x44 |
| `near-me-rounded.svg` | 1 | 48x48 |
| `nest-cam-iq-rounded-4.svg` | 1 | 72x72 |
| `person-rounded-2.svg` | 1 | 72x72 |
| `ponto-proximo.svg` | 1 | 59x59 |
| `progress-bars.svg` | 1 | 159x6 |
| `rectangle-1-5.svg` | 1 | 69x6 |
| `rectangle-1-8.svg` | 1 | 92x9 |
| `school-rounded.svg` | 1 | 79x79 |
| `star-rounded.svg` | 1 | 28x28 |
| `swap-vert-rounded.svg` | 1 | 39x39 |
| `switch.svg` | 1 | 78x48 |
| `text.svg` | 1 | 207x132 |
| `user-location.svg` | 1 | 59x59 |
| `vector.svg` | 1 | 161x106 |
