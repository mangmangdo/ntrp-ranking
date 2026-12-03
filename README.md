# NTRP 랭킹전 웹앱 올리기 (비용 0원)

이 폴더의 파일을 GitHub에 올리면 Vercel이 자동으로 웹사이트를 만들어 줘요.
GitHub에 파일을 다시 올릴 때마다 사이트도 1분 안에 저절로 바뀌어요.

| 파일 | 역할 |
|---|---|
| `index.html` | 앱 전체 (화면, NTRP 계산, 랭킹) |
| `config.js` | 저장소(Supabase) 주소와 키. **여기만 직접 채우면 돼요** |
| `supabase.sql` | 저장소에 표와 권한 규칙을 만드는 명령 |

모두 무료 요금제로 충분해요. 신용카드 등록이 필요 없어요.

---

## 1단계. Supabase 만들기 (데이터 저장소, 약 10분)

1. https://supabase.com 에 GitHub 계정으로 가입해요.
2. **New project**를 누르고 아래처럼 만들어요.
   - 이름: `ntrp-ranking` (아무거나 괜찮아요)
   - Database password: 아무 비밀번호나 넣고 따로 적어 두세요
   - Region: **Northeast Asia (Seoul)**
3. 프로젝트가 만들어지면 왼쪽 메뉴의 **SQL Editor**로 가서 **New query**를 눌러요.
4. `supabase.sql` 파일 내용을 전부 복사해 붙여넣고 **Run**을 눌러요. "Success"가 나오면 돼요.
5. 왼쪽 아래 **Project Settings → API Keys**(또는 **Data API**)에서 두 가지를 복사해요.
   - **Project URL**: `https://xxxx.supabase.co` 형태
   - **Publishable key** (`sb_publishable_...`), 또는 Legacy 탭의 **anon public** 키
   - ⚠️ `secret` / `service_role` 키는 절대 쓰지 마세요.
6. `config.js`를 열어 두 값을 붙여넣어요.

```js
window.APP_CONFIG = {
  SUPABASE_URL: "https://xxxx.supabase.co",
  SUPABASE_ANON_KEY: "sb_publishable_xxxx"
};
```

## 2단계. GitHub에 올리기 (약 5분)

1. https://github.com 에서 오른쪽 위 **+ → New repository**를 눌러요.
2. 이름은 `ntrp-ranking`, **Public**이나 **Private** 아무거나 괜찮아요. **Create repository**를 눌러요.
3. 새 저장소 화면에서 **uploading an existing file** 링크를 눌러요.
4. `index.html`, `config.js`, `supabase.sql`, `README.md` 네 파일을 끌어다 놓고 **Commit changes**를 눌러요.

## 3단계. Vercel에 연결하기 (약 3분)

1. https://vercel.com 에 **Continue with GitHub**으로 가입해요 (Hobby 무료).
2. **Add New → Project**를 누르고 `ntrp-ranking` 저장소 옆의 **Import**를 눌러요.
   목록에 안 보이면 **Adjust GitHub App Permissions**에서 이 저장소를 허용해요.
3. 설정은 건드리지 말고 (Framework Preset: **Other**) **Deploy**를 눌러요.
4. 1분쯤 뒤 `https://ntrp-ranking-xxxx.vercel.app` 같은 주소가 나와요. 이게 앱 주소예요.

## 4단계. 로그인 링크가 앱으로 돌아오게 하기 (2분)

1. Supabase → **Authentication → URL Configuration**으로 가요.
2. **Site URL**에 3단계의 Vercel 주소를 넣고 저장해요.
3. **Redirect URLs**에도 같은 주소를 추가해요 (예: `https://ntrp-ranking-xxxx.vercel.app/**`).

## 5단계. 나를 운영자로 지정하기 (2분)

1. Vercel 주소로 들어가서 내 이메일로 로그인하고 가입(닉네임, 설문)까지 마쳐요.
2. Supabase → **SQL Editor**에서 아래 한 줄의 이메일을 내 것으로 바꿔 실행해요.

```sql
insert into public.admins (user_id) select id from auth.users where email = '내이메일@example.com' on conflict do nothing;
```

3. 앱을 새로고침하면 **내 정보** 탭 아래에 **운영자** 칸이 생겨요.
   계정 없는 카페 회원 등록, 이의 제기 판정, 경기 무효 처리를 여기서 해요.

---

## 알아 둘 점

- **로그인 없이도 랭킹·클럽·교류전을 볼 수 있어요.** 가입, 결과 입력, 확인은 로그인해야 해요.
- **로그인 메일 개수 제한:** Supabase 기본 메일 서버는 한 시간에 보낼 수 있는 메일이 아주 적어요. 지인 몇 명이 시험할 때는 괜찮지만,
  카페에 공개하기 전에는 무료 메일 서비스(예: Brevo, 하루 300통 무료)를 Supabase → **Authentication → Emails → SMTP Settings**에 연결해야 해요.
  카카오 로그인으로 바꾸는 것도 가능해요 (카카오 개발자 앱 등록 필요).
- **Supabase 무료 프로젝트는 1주일 동안 아무도 안 쓰면 잠들어요.** 대시보드에서 **Restore**를 누르면 깨어나요. 데이터는 그대로예요.
- **앱을 고치려면** GitHub에서 `index.html`을 새 파일로 다시 올리면 돼요. Vercel이 자동으로 다시 배포해요.
- **권한 규칙 (supabase.sql):** 본인 프로필만 고칠 수 있고, 경기는 본인이 뛴 경기만 "확인 대기"로 올릴 수 있어요.
  확인과 이의 제기는 그 경기에 나온 선수만 할 수 있어요. 교류전 결과는 주최자가, 그 밖의 경기는 운영자만 바로 확정할 수 있어요.
- 남은 빈틈: 결과를 올린 사람이 앱 화면이 아닌 방법(직접 API 호출)으로 자기 경기를 확정할 수는 있어요. 회원이 늘면 서버 쪽 확인 함수로 막을 예정이에요.
- `config.js`를 채우지 않으면 앱은 예시 데이터만 보여줘요.
