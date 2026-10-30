# MOBIcode

App de mobilidade urbana de Londrina. Flutter em `frontend/`, Spring Boot em `backend/`
(da equipe), documentação e script do banco em `database/`.

## Rodar o app

Pré-requisito: [mise](https://mise.jdx.dev), que instala o Flutter 3.47.4. Na primeira vez, em `frontend/`: `mise trust && mise install`.

```bash
cd frontend
mise run dev:sim   # Linux desktop, API simulada em memória, não precisa do back
mise run dev       # Linux desktop contra o back em API_URL (padrão http://localhost:8080)
mise run web       # igual ao dev, no Chrome
```

`mise tasks` lista o resto (`test`, `analyze`).

## API simulada

Enquanto o back não roda de ponta a ponta, `dev:sim` responde `POST /api/usuario/login` e
`POST /api/usuario/cadastro` no formato do back da equipe. Os dados somem ao fechar o app.

| Campo | Valor |
|---|---|
| Login | `petcode@mobicode.dev`, CPF `00000000191` ou celular `43999990000` |
| Senha | `mobpet26` |

## Senha

O app não envia a senha em claro: manda SHA-256 dela com um sal fixo (`frontend/lib/auth/senha.dart`),
e o back aplicaria BCrypt sobre esse hash. Isso não substitui HTTPS.
