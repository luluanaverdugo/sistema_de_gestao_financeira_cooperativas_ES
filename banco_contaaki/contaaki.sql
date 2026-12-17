-- ContaAki | Banco de dados relacional MySQL 8.0.16+ (InnoDB)
-- Fonte: ES_backend_Windows_MySQL.zip, Django 5.2.20 / DRF 3.18.3.
-- Estado final: finance 0001_initial e 0002_integridade_categorias_cofrinhos,
-- mais as migrações nativas de auth, contenttypes, sessions e authtoken.
--
-- IMPORTANTE: execute UMA VEZ em uma instância sem as tabelas do projeto.
-- Se contaaki_django já tiver tabelas, NÃO execute este script nela.
-- Para um banco separado, altere o nome nos comandos CREATE DATABASE e USE
-- e configure MYSQL_DATABASE em backend/.env com o mesmo nome.
-- Não há DROP, DELETE, contas, senhas, tokens ou dados financeiros reais.
-- As linhas iniciais são apenas metadados técnicos do Django.
-- Regras CASCADE/RESTRICT dos models são aplicadas pelo ORM do Django;
-- as FKs SQL seguem o padrão emitido pelo backend MySQL do Django.
-- Validação: DDL gerado offline e confrontado com migrações em SQLite.
-- Não executado em um servidor MySQL neste ambiente.

CREATE DATABASE IF NOT EXISTS `contaaki_django`
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;
USE `contaaki_django`;
SET NAMES utf8mb4;

-- 1. Estrutura das 16 tabelas

-- Permissões de acesso geradas pelo Django.
CREATE TABLE `auth_permission` (
    `id` integer AUTO_INCREMENT NOT NULL PRIMARY KEY,
    `name` varchar(255) NOT NULL,
    `content_type_id` integer NOT NULL,
    `codename` varchar(100) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Grupos de usuários.
CREATE TABLE `auth_group` (
    `id` integer AUTO_INCREMENT NOT NULL PRIMARY KEY,
    `name` varchar(150) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Associação N:N de grupos e permissões.
CREATE TABLE `auth_group_permissions` (
    `id` bigint AUTO_INCREMENT NOT NULL PRIMARY KEY,
    `group_id` integer NOT NULL,
    `permission_id` integer NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Tokens de autenticação da API (um por usuário).
CREATE TABLE `authtoken_token` (
    `key` varchar(40) NOT NULL PRIMARY KEY,
    `created` datetime(6) NOT NULL,
    `user_id` bigint NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Modelos registrados pelo Django.
CREATE TABLE `django_content_type` (
    `id` integer AUTO_INCREMENT NOT NULL PRIMARY KEY,
    `app_label` varchar(100) NOT NULL,
    `model` varchar(100) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Contas de usuários; senha armazenada como hash pelo Django.
CREATE TABLE `finance_usuario` (
    `id` bigint AUTO_INCREMENT NOT NULL PRIMARY KEY,
    `password` varchar(128) NOT NULL,
    `last_login` datetime(6) NULL,
    `is_superuser` bool NOT NULL,
    `username` varchar(150) NOT NULL UNIQUE,
    `first_name` varchar(150) NOT NULL,
    `last_name` varchar(150) NOT NULL,
    `is_staff` bool NOT NULL,
    `is_active` bool NOT NULL,
    `date_joined` datetime(6) NOT NULL,
    `email` varchar(254) NOT NULL UNIQUE,
    `telefone` varchar(20) NOT NULL,
    `nascimento` date NULL,
    `tamanho_texto` varchar(10) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Associação N:N de usuários e grupos.
CREATE TABLE `finance_usuario_groups` (
    `id` bigint AUTO_INCREMENT NOT NULL PRIMARY KEY,
    `usuario_id` bigint NOT NULL,
    `group_id` integer NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Associação N:N de usuários e permissões individuais.
CREATE TABLE `finance_usuario_user_permissions` (
    `id` bigint AUTO_INCREMENT NOT NULL PRIMARY KEY,
    `usuario_id` bigint NOT NULL,
    `permission_id` integer NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Cofrinhos, valores-alvo e valores guardados.
CREATE TABLE `finance_caixinha` (
    `id` bigint AUTO_INCREMENT NOT NULL PRIMARY KEY,
    `nome` varchar(80) NOT NULL,
    `objetivo_valor` numeric(12, 2) NOT NULL,
    `valor_guardado` numeric(12, 2) NOT NULL,
    `observacoes` longtext NOT NULL,
    `usuario_id` bigint NOT NULL,
    CONSTRAINT `caixinha_valores_validos` CHECK ((`objetivo_valor` > 0 AND `valor_guardado` >= 0)),
    CONSTRAINT `caixinha_usuario_nome` UNIQUE (`usuario_id`, `nome`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Categorias de entrada e saída; pai_id permite subcategorias.
CREATE TABLE `finance_categoria` (
    `id` bigint AUTO_INCREMENT NOT NULL PRIMARY KEY,
    `nome` varchar(80) NOT NULL,
    `tipo` varchar(7) NOT NULL,
    `pai_id` bigint NULL,
    `usuario_id` bigint NOT NULL,
    CONSTRAINT `subcategoria_de_saida` CHECK ((`pai_id` IS NULL OR `tipo` = 'saida'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Entradas e saídas financeiras dos usuários.
CREATE TABLE `finance_movimentacao` (
    `id` bigint AUTO_INCREMENT NOT NULL PRIMARY KEY,
    `tipo` varchar(7) NOT NULL,
    `descricao` varchar(150) NOT NULL,
    `valor` numeric(12, 2) NOT NULL,
    `data` date NOT NULL,
    `forma` varchar(20) NOT NULL,
    `banco` varchar(80) NOT NULL,
    `categoria_id` bigint NOT NULL,
    `usuario_id` bigint NOT NULL,
    CONSTRAINT `mov_valor_positivo` CHECK (`valor` > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Vínculo entre cofrinho e lançamento no extrato (1:1 com o extrato).
CREATE TABLE `finance_movimentocaixinha` (
    `id` bigint AUTO_INCREMENT NOT NULL PRIMARY KEY,
    `tipo` varchar(8) NOT NULL,
    `caixinha_id` bigint NOT NULL,
    `extrato_id` bigint NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Planejamento financeiro mensal por usuário.
CREATE TABLE `finance_planejamento` (
    `id` bigint AUTO_INCREMENT NOT NULL PRIMARY KEY,
    `mes` date NOT NULL,
    `renda_estimada` numeric(12, 2) NOT NULL,
    `limite_geral` numeric(12, 2) NOT NULL,
    `usuario_id` bigint NOT NULL,
    CONSTRAINT `planejamento_mes_unico` UNIQUE (`usuario_id`, `mes`),
    CONSTRAINT `planejamento_nao_negativo` CHECK ((`limite_geral` >= 0 AND `renda_estimada` >= 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Limites de gasto por categoria dentro de um planejamento.
CREATE TABLE `finance_metagasto` (
    `id` bigint AUTO_INCREMENT NOT NULL PRIMARY KEY,
    `limite` numeric(12, 2) NOT NULL,
    `categoria_id` bigint NOT NULL,
    `planejamento_id` bigint NOT NULL,
    CONSTRAINT `meta_categoria_unica` UNIQUE (`planejamento_id`, `categoria_id`),
    CONSTRAINT `meta_limite_positivo` CHECK (`limite` > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Sessões gerenciadas pelo Django.
CREATE TABLE `django_session` (
    `session_key` varchar(40) NOT NULL PRIMARY KEY,
    `session_data` longtext NOT NULL,
    `expire_date` datetime(6) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Histórico de migrações correspondente ao esquema abaixo.
CREATE TABLE `django_migrations` (
    `id` bigint AUTO_INCREMENT NOT NULL PRIMARY KEY,
    `app` varchar(255) NOT NULL,
    `name` varchar(255) NOT NULL,
    `applied` datetime(6) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 2. Chaves estrangeiras, restrições de unicidade e índices

ALTER TABLE `auth_permission` ADD CONSTRAINT `auth_permission_content_type_id_codename_01ab375a_uniq` UNIQUE (`content_type_id`, `codename`);

ALTER TABLE `auth_permission` ADD CONSTRAINT `auth_permission_content_type_id_2f476e4b_fk_django_co` FOREIGN KEY (`content_type_id`) REFERENCES `django_content_type` (`id`);

ALTER TABLE `auth_group_permissions` ADD CONSTRAINT `auth_group_permissions_group_id_permission_id_0cd325b0_uniq` UNIQUE (`group_id`, `permission_id`);

ALTER TABLE `auth_group_permissions` ADD CONSTRAINT `auth_group_permissions_group_id_b120cbf9_fk_auth_group_id` FOREIGN KEY (`group_id`) REFERENCES `auth_group` (`id`);

ALTER TABLE `auth_group_permissions` ADD CONSTRAINT `auth_group_permissio_permission_id_84c5c92e_fk_auth_perm` FOREIGN KEY (`permission_id`) REFERENCES `auth_permission` (`id`);

ALTER TABLE `authtoken_token` ADD CONSTRAINT `authtoken_token_user_id_35299eff_fk_finance_usuario_id` FOREIGN KEY (`user_id`) REFERENCES `finance_usuario` (`id`);

ALTER TABLE `django_content_type` ADD CONSTRAINT `django_content_type_app_label_model_76bd3d3b_uniq` UNIQUE (`app_label`, `model`);

ALTER TABLE `finance_usuario_groups` ADD CONSTRAINT `finance_usuario_groups_usuario_id_group_id_8ba9bb00_uniq` UNIQUE (`usuario_id`, `group_id`);

ALTER TABLE `finance_usuario_groups` ADD CONSTRAINT `finance_usuario_groups_usuario_id_4649bd69_fk_finance_usuario_id` FOREIGN KEY (`usuario_id`) REFERENCES `finance_usuario` (`id`);

ALTER TABLE `finance_usuario_groups` ADD CONSTRAINT `finance_usuario_groups_group_id_3eed7dab_fk_auth_group_id` FOREIGN KEY (`group_id`) REFERENCES `auth_group` (`id`);

ALTER TABLE `finance_usuario_user_permissions` ADD CONSTRAINT `finance_usuario_user_per_usuario_id_permission_id_3d1ebacc_uniq` UNIQUE (`usuario_id`, `permission_id`);

ALTER TABLE `finance_usuario_user_permissions` ADD CONSTRAINT `finance_usuario_user_usuario_id_849f0667_fk_finance_u` FOREIGN KEY (`usuario_id`) REFERENCES `finance_usuario` (`id`);

ALTER TABLE `finance_usuario_user_permissions` ADD CONSTRAINT `finance_usuario_user_permission_id_6bcd739f_fk_auth_perm` FOREIGN KEY (`permission_id`) REFERENCES `auth_permission` (`id`);

ALTER TABLE `finance_caixinha` ADD CONSTRAINT `finance_caixinha_usuario_id_59a72fb1_fk_finance_usuario_id` FOREIGN KEY (`usuario_id`) REFERENCES `finance_usuario` (`id`);

ALTER TABLE `finance_categoria` ADD CONSTRAINT `finance_categoria_pai_id_70ffaedc_fk_finance_categoria_id` FOREIGN KEY (`pai_id`) REFERENCES `finance_categoria` (`id`);

ALTER TABLE `finance_categoria` ADD CONSTRAINT `finance_categoria_usuario_id_dfe95a61_fk_finance_usuario_id` FOREIGN KEY (`usuario_id`) REFERENCES `finance_usuario` (`id`);

CREATE INDEX `finance_cat_usuario_831676_idx` ON `finance_categoria` (`usuario_id`, `tipo`, `nome`);

ALTER TABLE `finance_movimentacao` ADD CONSTRAINT `finance_movimentacao_categoria_id_a7a34451_fk_finance_c` FOREIGN KEY (`categoria_id`) REFERENCES `finance_categoria` (`id`);

ALTER TABLE `finance_movimentacao` ADD CONSTRAINT `finance_movimentacao_usuario_id_ebd60b83_fk_finance_usuario_id` FOREIGN KEY (`usuario_id`) REFERENCES `finance_usuario` (`id`);

CREATE INDEX `finance_mov_usuario_efabb6_idx` ON `finance_movimentacao` (`usuario_id`, `data`);

ALTER TABLE `finance_movimentocaixinha` ADD CONSTRAINT `finance_movimentocai_caixinha_id_16cf7310_fk_finance_c` FOREIGN KEY (`caixinha_id`) REFERENCES `finance_caixinha` (`id`);

ALTER TABLE `finance_movimentocaixinha` ADD CONSTRAINT `finance_movimentocai_extrato_id_f193c583_fk_finance_m` FOREIGN KEY (`extrato_id`) REFERENCES `finance_movimentacao` (`id`);

ALTER TABLE `finance_planejamento` ADD CONSTRAINT `finance_planejamento_usuario_id_7374e39c_fk_finance_usuario_id` FOREIGN KEY (`usuario_id`) REFERENCES `finance_usuario` (`id`);

ALTER TABLE `finance_metagasto` ADD CONSTRAINT `finance_metagasto_categoria_id_14821d7d_fk_finance_categoria_id` FOREIGN KEY (`categoria_id`) REFERENCES `finance_categoria` (`id`);

ALTER TABLE `finance_metagasto` ADD CONSTRAINT `finance_metagasto_planejamento_id_3f00f521_fk_finance_p` FOREIGN KEY (`planejamento_id`) REFERENCES `finance_planejamento` (`id`);

CREATE INDEX `django_session_expire_date_a5c62663` ON `django_session` (`expire_date`);

-- 3. Metadados iniciais do Django (sem usuários ou dados financeiros)
START TRANSACTION;

INSERT INTO `django_content_type` (`id`, `app_label`, `model`) VALUES
    (1, 'auth', 'permission'),
    (2, 'auth', 'group'),
    (3, 'contenttypes', 'contenttype'),
    (4, 'sessions', 'session'),
    (5, 'authtoken', 'token'),
    (6, 'authtoken', 'tokenproxy'),
    (7, 'finance', 'usuario'),
    (8, 'finance', 'caixinha'),
    (9, 'finance', 'categoria'),
    (10, 'finance', 'movimentacao'),
    (11, 'finance', 'movimentocaixinha'),
    (12, 'finance', 'planejamento'),
    (13, 'finance', 'metagasto');

INSERT INTO `auth_permission` (`id`, `name`, `content_type_id`, `codename`) VALUES
    (1, 'Can add permission', 1, 'add_permission'),
    (2, 'Can change permission', 1, 'change_permission'),
    (3, 'Can delete permission', 1, 'delete_permission'),
    (4, 'Can view permission', 1, 'view_permission'),
    (5, 'Can add group', 2, 'add_group'),
    (6, 'Can change group', 2, 'change_group'),
    (7, 'Can delete group', 2, 'delete_group'),
    (8, 'Can view group', 2, 'view_group'),
    (9, 'Can add content type', 3, 'add_contenttype'),
    (10, 'Can change content type', 3, 'change_contenttype'),
    (11, 'Can delete content type', 3, 'delete_contenttype'),
    (12, 'Can view content type', 3, 'view_contenttype'),
    (13, 'Can add session', 4, 'add_session'),
    (14, 'Can change session', 4, 'change_session'),
    (15, 'Can delete session', 4, 'delete_session'),
    (16, 'Can view session', 4, 'view_session'),
    (17, 'Can add Token', 5, 'add_token'),
    (18, 'Can change Token', 5, 'change_token'),
    (19, 'Can delete Token', 5, 'delete_token'),
    (20, 'Can view Token', 5, 'view_token'),
    (21, 'Can add Token', 6, 'add_tokenproxy'),
    (22, 'Can change Token', 6, 'change_tokenproxy'),
    (23, 'Can delete Token', 6, 'delete_tokenproxy'),
    (24, 'Can view Token', 6, 'view_tokenproxy'),
    (25, 'Can add user', 7, 'add_usuario'),
    (26, 'Can change user', 7, 'change_usuario'),
    (27, 'Can delete user', 7, 'delete_usuario'),
    (28, 'Can view user', 7, 'view_usuario'),
    (29, 'Can add caixinha', 8, 'add_caixinha'),
    (30, 'Can change caixinha', 8, 'change_caixinha'),
    (31, 'Can delete caixinha', 8, 'delete_caixinha'),
    (32, 'Can view caixinha', 8, 'view_caixinha'),
    (33, 'Can add categoria', 9, 'add_categoria'),
    (34, 'Can change categoria', 9, 'change_categoria'),
    (35, 'Can delete categoria', 9, 'delete_categoria'),
    (36, 'Can view categoria', 9, 'view_categoria'),
    (37, 'Can add movimentacao', 10, 'add_movimentacao'),
    (38, 'Can change movimentacao', 10, 'change_movimentacao'),
    (39, 'Can delete movimentacao', 10, 'delete_movimentacao'),
    (40, 'Can view movimentacao', 10, 'view_movimentacao'),
    (41, 'Can add movimento caixinha', 11, 'add_movimentocaixinha'),
    (42, 'Can change movimento caixinha', 11, 'change_movimentocaixinha'),
    (43, 'Can delete movimento caixinha', 11, 'delete_movimentocaixinha'),
    (44, 'Can view movimento caixinha', 11, 'view_movimentocaixinha'),
    (45, 'Can add planejamento', 12, 'add_planejamento'),
    (46, 'Can change planejamento', 12, 'change_planejamento'),
    (47, 'Can delete planejamento', 12, 'delete_planejamento'),
    (48, 'Can view planejamento', 12, 'view_planejamento'),
    (49, 'Can add meta gasto', 13, 'add_metagasto'),
    (50, 'Can change meta gasto', 13, 'change_metagasto'),
    (51, 'Can delete meta gasto', 13, 'delete_metagasto'),
    (52, 'Can view meta gasto', 13, 'view_metagasto');

-- Histórico da estrutura já criada acima; evita reaplicar as mesmas migrações.

INSERT INTO `django_migrations` (`app`, `name`, `applied`) VALUES
    ('contenttypes', '0001_initial', UTC_TIMESTAMP(6)),
    ('contenttypes', '0002_remove_content_type_name', UTC_TIMESTAMP(6)),
    ('auth', '0001_initial', UTC_TIMESTAMP(6)),
    ('auth', '0002_alter_permission_name_max_length', UTC_TIMESTAMP(6)),
    ('auth', '0003_alter_user_email_max_length', UTC_TIMESTAMP(6)),
    ('auth', '0004_alter_user_username_opts', UTC_TIMESTAMP(6)),
    ('auth', '0005_alter_user_last_login_null', UTC_TIMESTAMP(6)),
    ('auth', '0006_require_contenttypes_0002', UTC_TIMESTAMP(6)),
    ('auth', '0007_alter_validators_add_error_messages', UTC_TIMESTAMP(6)),
    ('auth', '0008_alter_user_username_max_length', UTC_TIMESTAMP(6)),
    ('auth', '0009_alter_user_last_name_max_length', UTC_TIMESTAMP(6)),
    ('auth', '0010_alter_group_name_max_length', UTC_TIMESTAMP(6)),
    ('auth', '0011_update_proxy_permissions', UTC_TIMESTAMP(6)),
    ('auth', '0012_alter_user_first_name_max_length', UTC_TIMESTAMP(6)),
    ('finance', '0001_initial', UTC_TIMESTAMP(6)),
    ('authtoken', '0001_initial', UTC_TIMESTAMP(6)),
    ('authtoken', '0002_auto_20160226_1747', UTC_TIMESTAMP(6)),
    ('authtoken', '0003_tokenproxy', UTC_TIMESTAMP(6)),
    ('authtoken', '0004_alter_tokenproxy_options', UTC_TIMESTAMP(6)),
    ('finance', '0002_integridade_categorias_cofrinhos', UTC_TIMESTAMP(6)),
    ('sessions', '0001_initial', UTC_TIMESTAMP(6));
COMMIT;

-- 4. Conferência após a instalação
SHOW TABLES;
