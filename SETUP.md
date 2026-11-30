# 설정 안내 — Clerk 로그인 + Supabase + Vercel

이 앱은 세 가지 서비스를 씁니다. 모두 무료 요금제로 시작할 수 있습니다.

| 서비스 | 하는 일 |
|---|---|
| Clerk | 선생님 로그인 (이메일·구글 등) |
| Supabase | 학생 명단·출결·외박 기록 저장 |
| Vercel | 웹사이트 주소로 앱 올리기 |

## 1. Clerk 만들기

1. https://dashboard.clerk.com 에서 가입하고 **Create application**을 누릅니다.
2. 이름은 `자습일지`처럼 정하고, 로그인 방법(이메일, Google 등)을 고릅니다.
3. **API Keys** 메뉴에서 **Publishable key**(`pk_test_...`로 시작)를 복사해 둡니다.
   - **Secret key**(`sk_...`)는 필요 없습니다. 어디에도 넣지 마세요.
4. https://dashboard.clerk.com/setup/supabase 로 들어가 **Activate Supabase integration**을 누릅니다.
   - 화면에 나오는 **Clerk domain**(예: `xxx.clerk.accounts.dev`)을 복사해 둡니다.

## 2. Supabase 만들기

1. https://supabase.com/dashboard 에서 **New project**를 만듭니다. 지역은 `Northeast Asia (Seoul)`을 고르세요.
2. **Authentication → Sign In / Providers → Third Party Auth → Add provider → Clerk**를 누릅니다. 1-4에서 복사한 Clerk domain을 붙여넣고 저장합니다.
3. **SQL Editor**를 열고, 이 저장소의 `supabase/schema.sql` 내용을 전부 붙여넣은 뒤 **Run**을 누릅니다.
   - 이어서 `supabase/import_sheet.sql`(스프레드시트의 선진실 명단·학원 일정·통학생·스카 일정)도 붙여넣고 **Run**을 누릅니다. 이 파일은 **처음 한 번만** 실행합니다. 나중에 다시 실행하면 앱에서 고친 선진실 표시와 학원 일정이 시트 내용으로 되돌아갑니다.
   - `schema.sql`은 언제 다시 실행해도 데이터가 바뀌지 않습니다.
4. **Project Settings → API**에서 다음 두 가지를 복사해 둡니다.
   - **Project URL** (`https://xxxx.supabase.co`)
   - **anon public** 키
   - **service_role** 키는 필요 없습니다. 어디에도 넣지 마세요.

## 3. config.js 채우기

`config.js`를 열어 복사해 둔 값 세 개를 넣습니다. 세 값은 원래 공개되어도 되는 값이라 깃허브에 올려도 됩니다.

```js
window.APP_CONFIG = {
  clerkPublishableKey: 'pk_test_...',
  supabaseUrl: 'https://xxxx.supabase.co',
  supabaseAnonKey: 'eyJ...',
};
```

## 4. Vercel에 올리기

1. https://vercel.com 에 깃허브 계정으로 가입합니다.
2. **Add New → Project**에서 `woowuuk-lab/selfstudycheck` 저장소를 **Import** 합니다.
3. Framework Preset은 **Other**로 두고, 빌드 설정은 비워 둔 채 **Deploy**를 누릅니다.
4. 배포가 끝나면 `https://selfstudycheck-xxxx.vercel.app` 같은 주소가 생깁니다.
   - 운영용 브랜치는 `main`입니다. **Settings → Git → Production Branch**가 `main`인지 확인합니다.
5. 외박 붙여넣기(Claude 분석)를 쓰려면 **Settings → Environment Variables**에 아래 세 값을 넣고 다시 배포합니다.
   - `ANTHROPIC_API_KEY` — https://platform.claude.com 에서 만든 Claude API 키. 서버에만 두는 비밀 값이므로 `config.js`에는 절대 넣지 않습니다.
   - `SUPABASE_URL`, `SUPABASE_ANON_KEY` — `config.js`의 `supabaseUrl`, `supabaseAnonKey`와 같은 값. 분석을 부른 사람이 승인된 선생님인지 확인할 때 씁니다.
   - 분석 한 번마다 Claude API 사용료가 듭니다.

## 5. 처음 쓰기

1. Vercel 주소로 들어가 본인 계정으로 로그인합니다.
2. 관리자가 아직 없으므로 **첫 관리자로 등록하기** 버튼이 보입니다. 눌러서 관리자가 됩니다. (관리자가 생기면 이 버튼은 다른 사람에게 다시 나오지 않습니다.)
3. 다른 선생님은 로그인 후 **접근 요청하기**를 누르고, 관리자가 **관리자 모드**에서 승인합니다.

## 내 컴퓨터에서 확인하기

```sh
python -m http.server 8000
```
브라우저에서 http://localhost:8000 을 엽니다. Clerk 개발용 키(`pk_test_`)는 localhost에서도 동작합니다.
