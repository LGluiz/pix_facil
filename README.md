# 💚 Pix Fácil

> **Cobrar nunca foi tão simples.**

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white)
![SQLite](https://img.shields.io/badge/SQLite-Offline--First-003B57?logo=sqlite&logoColor=white)
![Arquitetura](https://img.shields.io/badge/Arquitetura-MVVM-16A36A)
![Status](https://img.shields.io/badge/Versão-MVP%201.0-0D8051)

---

## 🎯 Sobre o projeto e sua intenção

O **Pix Fácil** nasceu para resolver uma dor muito comum no dia a dia de **pequenos comerciantes, vendedores autônomos, prestadores de serviços e pessoas que vendem informalmente**: gerar cobranças Pix com valor exato de forma rápida, profissional e segura — **sem precisar abrir o aplicativo do banco na frente do cliente, sem pagar taxas de maquininha e sem depender de conexão com a internet**.

Na prática, o vendedor cadastra suas chaves Pix (e, opcionalmente, seus produtos), monta a cobrança somando itens ou digitando um valor manual na calculadora integrada e gera na hora um **QR Code Pix estático oficial (padrão BR Code / Banco Central)** pronto para o cliente escanear ou pagar via **Pix Copia e Cola**.

Além de ser um produto funcional voltado a um problema real, o projeto foi concebido como peça de **portfólio de engenharia Flutter**, aplicando boas práticas de arquitetura, precisão financeira em centavos, persistência local robusta, design system próprio e testes automatizados.

---

## 📱 Telas do aplicativo

<table>
  <tr>
    <td align="center">
      <img src="assets/screenshots/home.png" width="210" alt="Tela inicial do Pix Fácil" /><br />
      <sub><b>Início</b></sub>
    </td>
    <td align="center">
      <img src="assets/screenshots/produtos.png" width="210" alt="Tela de Produtos" /><br />
      <sub><b>Produtos</b></sub>
    </td>
    <td align="center">
      <img src="assets/screenshots/chaves_pix.png" width="210" alt="Tela de Chaves Pix" /><br />
      <sub><b>Chaves Pix</b></sub>
    </td>
    <td align="center">
      <img src="assets/screenshots/historico.png" width="210" alt="Tela de Histórico" /><br />
      <sub><b>Histórico</b></sub>
    </td>
  </tr>
</table>

---

## ✨ Funcionalidades (MVP 1.0)

- **Onboarding descomplicado:** configuração inicial do recebedor (nome, cidade e primeira chave Pix) em poucos segundos, sem criação de conta ou login.
- **Múltiplas chaves Pix:** cadastre quantos perfis desejar (**CPF, CNPJ, Telefone, E-mail e Chave Aleatória/EVP**), com máscaras automáticas em tempo real, validação matemática real (dígitos verificadores de CPF/CNPJ, DDDs oficiais ANATEL, e-mail e 32 hex/UUID) e seleção de chave padrão.
- **Catálogo de produtos (opcional):** cadastre, edite, ative/desative e exclua produtos ou serviços com preços armazenados em centavos.
- **Nova cobrança flexível:** combine produtos com controle de quantidade e/ou use a calculadora manual em centavos — funciona perfeitamente mesmo sem nenhum produto cadastrado.
- **QR Code + Pix Copia e Cola instantâneos:** geração 100% local e offline do payload EMVCo/BCB com validação estrutural e de **CRC16-CCITT** antes de renderizar o QR Code.
- **Compartilhamento completo:** envie a imagem do cartão com QR Code em alta nitidez junto com o código Pix Copia e Cola para WhatsApp e outros apps.
- **Histórico imutável de cobranças:** todas as cobranças são salvas localmente com snapshot dos dados do recebedor e dos produtos praticados na venda. Editar ou excluir produtos/chaves depois não altera o histórico.
- **Controle manual de status:** filtre por **Pendentes**, **Pagas** e **Canceladas**, marcando pagamentos manualmente após conferir no extrato bancário.
- **Temas Claro, Escuro e Automático:** alternância rápida na Home ou nas Configurações, com persistência da preferência do usuário.
- **Interface responsiva:** adaptação fluida entre smartphones (`NavigationBar` + BottomSheets) e tablets/telas largas `>= 600dp` (`NavigationRail` + abertura de formulários como telas dedicadas).

---

## 🧠 Destaques técnicos e arquitetura

O projeto foi estruturado priorizando clareza, manutenibilidade e testabilidade:

- **Arquitetura MVVM com `ChangeNotifier` e `ListenableBuilder`:**
  - Views estritamente declarativas (sem `setState`, sem lógica de negócio e sem controladores de formulário soltos na UI).
  - ViewModels dedicadas por tela e modal, com gerenciamento limpo de ciclo de vida (`dispose`).
- **Motor Pix 100% puro em Dart (`lib/core/pix/`):**
  - Totalmente desacoplado do Flutter para facilitar reuso e testes unitários.
  - Implementa montagem TLV conforme o **Manual de Padrões para Iniciação do Pix (Banco Central / EMVCo QRCPS-MPM)**, sanitização ASCII (remoção de acentos e limites oficiais de tamanho), cálculo de **CRC16-CCITT (`0x1021`, init `0xFFFF`)** e validação estrutural completa.
- **Precisão monetária absoluta:**
  - Todos os valores são manipulados e persistidos como inteiros em **centavos (`int`)**, eliminando erros de ponto flutuante (`double`).
- **Persistência local Offline-First (`SQLite`):**
  - Esquema relacional (`pix_profiles`, `products`, `transactions`, `transaction_items`) com suporte a transações atômicas e integridade histórica via snapshots.
  - Modelos escritos manualmente (`fromJson` / `toJson`), sem dependência de geradores de código (`build_runner`), garantindo builds rápidos.
- **Design System próprio (Esmeralda):**
  - Tokens centralizados de cores, tipografia (`Inter` com fallback offline seguro), espaçamentos em grade de `4px`, raios padronizados (`12px` campos / `16px` cards), botões com altura mínima de `52px` e ícones **Lucide**.

---

## 🎨 Identidade visual

| Token | Hex | Aplicação |
| :--- | :---: | :--- |
| **Primary** | `#16A36A` | Ações principais e destaques |
| **Primary Dark** | `#0D8051` | Estados pressionados e contraste |
| **Secondary** | `#193B2E` | Superfícies de destaque e elementos secundários |
| **Accent** | `#A3E6C1` | Destaques suaves |
| **Background Light / Surface Light** | `#F6F8F7` / `#FFFFFF` | Fundo e cards no modo claro |
| **Background Dark / Surface Dark** | `#101713` / `#1A241E` | Fundo e cards no modo escuro |

---

## 📂 Estrutura do projeto

```text
lib/
├── main.dart
├── core/
│   ├── navigation/     # Navegação centralizada (Rota, RouteName, routeObserver)
│   ├── pix/            # Motor Pix puro em Dart (CRC16, BR Code builder/validator, chaves)
│   ├── service/        # Injeção de dependências local e compartilhamento de QR Code PNG
│   ├── style/          # Design System (cores, tamanhos, tipografia e temas claro/escuro)
│   └── util/           # Formatadores (moeda em centavos, máscaras de chave Pix), storage e utilitários
├── data/
│   ├── datasource/     # Banco de dados local SQLite (AppDatabase)
│   ├── model/          # PixProfileModel, ProductModel, TransactionModel, TransactionItemModel
│   └── repository/     # PixProfileRepository, ProductRepository, TransactionRepository
└── ui/
    ├── dialog/         # Modais adaptativos (BottomSheet < 600dp / Screen >= 600dp)
    ├── widget/         # Componentes reutilizáveis (AppButton, AppCard, PixQrCard, StatusBadge...)
    └── screen/         # Splash, Onboarding, Home, Nova Cobrança, Resultado Pix, Produtos,
                        # Chaves Pix, Histórico, Detalhes da Cobrança e Configurações
test/
├── pix_engine_test.dart             # Vetor oficial CRC16 BCB (1D3D), BR Code, máscaras e validações
├── persistence_and_charge_test.dart # SQLite em memória, cálculos em centavos e imutabilidade histórica
└── widget_test.dart                 # Tokens do Design System e persistência de tema
```

---

## 🚀 Como executar

### Pré-requisitos
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.x ou superior)
- Emulador Android, Simulador iOS ou dispositivo físico conectado

### Rodar o aplicativo

```bash
# 1. Instale as dependências
flutter pub get

# 2. Confira os dispositivos disponíveis
flutter devices

# 3. Execute o aplicativo
flutter run
```

### Executar análise estática e testes

```bash
# Análise estática
flutter analyze

# Testes unitários (Motor Pix, SQLite, Cálculos e Temas)
flutter test
```

---

## 🔒 Transparência e segurança

- O **Pix Fácil** **não é uma instituição financeira**, não intermedeia transferências e não possui integração bancária.
- O aplicativo **nunca coleta** senhas bancárias, dados de cartão ou credenciais financeiras.
- **Regra fundamental:** gerar um QR Code Pix não significa que o pagamento foi efetuado. A confirmação de pagamento é sempre manual e deve ser feita somente após conferir o recebimento no aplicativo do seu banco.
- Todos os dados permanecem armazenados localmente no dispositivo do usuário (100% offline).

---

## 📄 Licença

Projeto desenvolvido para fins de estudo, uso prático e portfólio. Sinta-se à vontade para explorar o código e acompanhar a evolução.
