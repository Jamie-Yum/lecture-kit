/* ================================================================
   강연회 키트 · 설정 파일
   행사마다 이 파일만 고치면 홈페이지·신청서·관리자·진행 장표에 반영됩니다.
   금액은 모두 '원' 단위입니다.
   ================================================================ */
window.SITE = {
  /* ── 1. 행사 이름 ── */
  name: 'SAMPLE TALK SERIES',          // 영문 표기 (로고·장표)
  nameKo: '샘플 토크 시리즈',            // 한글 표기 (브라우저 탭·문자)
  wordmark: ['SAMPLE TALK', 'SERIES'],  // 첫 화면 큰 글씨 (줄 단위)
  tagline: '좋은 질문이 모이는 강연회',   // 첫 화면 작은 글씨
  host: '주최 단체',                    // 주최 (푸터·소개)
  url: '',                              // 배포 주소 예) https://example.com (공유 미리보기용)

  /* ── 2. 색 ── */
  colors: { accent: '#C9B37E', dark: '#141414', bg: '#F4F3EF' },

  /* ── 3. DB 연결 (Supabase → Project Settings → API) ── */
  db: {
    url: '',   // 예) https://abcdefgh.supabase.co
    key: ''    // anon public 키 (공개돼도 되는 키. service_role 키는 절대 넣지 마세요)
  },

  /* ── 4. 회차 ── */
  season: 'Season 1',
  sessionWord: 'Session',               // 회차 부르는 말 (Session / 회차 / Class …)
  sessions: [
    { n: 1, when: '2027.03' },
    { n: 2, when: '2027.06' },
    { n: 3, when: '2027.09' },
    { n: 4, when: '2027.12' }
  ],

  /* ── 5. 참가권 (홈페이지 카드 + 신청서 선택지 + 회비 계산) ── */
  passes: [
    { id: 'season', name: '1 Season', sub: '4회권 · 4 Sessions', price: 250000, tag: '한정 수량', note: '4회 전체 참여' },
    { id: 'single', name: 'Single', sub: '1회권', price: 90000, tag: '추후 오픈', note: '회차별로 별도 오픈 예정', soon: true }
  ],
  /* 특별 신청 링크: apply.html?t=아이디 — 신청 마감 중에도 열려 있음. 필요 없으면 [] */
  specialLinks: [
    { id: 'junior', label: '주니어', pass: '주니어 (4회권)', price: 120000, inviter: '주니어', desc: '주니어 전용 신청 페이지입니다.' }
  ],
  inviteOnly: true,                     // true면 신청서에 '초대자' 칸이 필수

  /* ── 6. 명단 구분 (운영진·후원사 등, 명찰 띠 색) ── */
  groups: [
    { id: 'host', label: '주최 멤버', color: '#5F7466' },
    { id: 'hoststaff', label: '주최 · 운영멤버', color: '#B8994F' },
    { id: 'staff', label: '운영멤버', color: '#3D5A80' }
  ],

  /* ── 7. 예산 ── */
  expenseCats: ['사례비', '장소', '식음', '기념품·인쇄', '기타'],

  /* ── 8. 기능 켜고 끄기 ── */
  features: {
    afterParty: true,   // 2부(뒤풀이) 참석 체크
    live: true,         // 현장 질문 QR
    nametags: true      // 명찰 만들기
  },

  /* ── 9. 홈페이지 문구 ── */
  content: {
    about: {
      title: ['더 나은 질문을 위해', '함께 모입니다.'],
      lead: ['샘플 토크 시리즈는 서로 다른 분야의 사람들이 모여 질문을 나누는 강연회입니다.',
             '연사의 이야기와 참가자의 질문이 만나 그날의 대화가 됩니다.'],
      items: [
        { h: 'Hosted by', p: '주최 단체 소개를 적어 주세요.' },
        { h: 'Guests', p: '회차마다 20명 내외의 참가자가 함께합니다.' },
        { h: 'Principle', p: '세션에서 오간 이야기는 외부에 공개하지 않습니다.' }
      ]
    },
    concept: {
      title: '일방적인 강연이 아닌 <span class="accent">질문 중심의 모임</span>',
      desc: '연사가 준비한 이야기를 듣는 강연이 아니라 참가자의 질문에서 출발합니다.',
      ours: ['참가자의 실제 고민과 질문을 사전에 수집', '질문을 바탕으로 연사가 이야기를 준비', '현장에서 진행자와 참가자가 질문을 이어감'],
      typical: ['연사가 준비한 이야기', '청중은 일방적으로 청취', '질문은 마지막 Q&A에 일부']
    },
    who: {
      title: '이런 분을 <span class="inl">초대합니다</span>',
      cards: [
        { h: '배우는 사람', p: '계속 성장하고 싶은 분' },
        { h: '해내는 사람', p: '직접 실행하며 배워 온 분' },
        { h: '고민하는 사람', p: '무엇이 옳은지 끊임없이 묻는 분' },
        { h: '듣는 사람', p: '다른 사람의 이야기를 존중하며 듣는 분' }
      ],
      foot: '나이, 분야, 직책과 상관없이 이런 분들을 모십니다.'
    },
    program: {
      title: '당신의 질문에서 <span class="inl">시작합니다</span>',
      desc: '미리 보낸 질문이 연사의 이야기가 되고, 그날의 대화가 됩니다.',
      steps: [
        { h: 'Question', p: '세션 전 연사 소개를 보고 묻고 싶은 질문을 남깁니다.' },
        { h: 'Question → Story', p: '연사가 질문을 읽고 답하는 경험을 준비합니다.' },
        { h: 'Session', p: '진행자가 질문을 연결하고 답변을 더 깊게 이끕니다.', flow: ['연사의 이야기', '사전 질문', '깊이 묻기', '현장 질문'] }
      ]
    },
    pass: { title: '참가 Pass', desc: '네 번의 세션을 모두 함께하는 시즌권으로 모집합니다.' },
    apply: {
      desc: '신청서를 접수하면 확인 후 참가 확정과 결제 안내를 드립니다.',
      steps: ['신청서 접수', '확인 후 참가 확정 및 결제 안내', '세션 전 연사 소개 · 사전 질문 · 세부 일정 안내']
    },
    faq: [
      { q: '누구나 참가할 수 있나요?', a: '초대를 받은 분만 참가할 수 있습니다.' },
      { q: '사전 질문은 꼭 써야 하나요?', a: '네. 이 모임은 참가자의 질문에서 시작합니다.' }
    ],
    closing: '좋은 질문이 모이는 자리에서 만나요.'
  }
};

/* ── 여기부터는 고치지 않아도 됩니다 ── */
(function (S) {
  const mix = (hex, t) => { const n = parseInt(hex.slice(1), 16), c = [n >> 16, (n >> 8) & 255, n & 255].map(v => Math.round(v + (255 - v) * t)); return '#' + c.map(v => v.toString(16).padStart(2, '0')).join(''); };
  window.GOLD = S.colors.accent;
  const r = document.documentElement.style;
  r.setProperty('--gold', S.colors.accent); r.setProperty('--gold2', mix(S.colors.accent, .25));
  S.sessionLabel = n => S.sessionWord + ' ' + String(n).padStart(2, '0');
  S.passLabel = p => `${p.name} (${p.sub}) · ${(p.price / 1e4).toLocaleString()}만원`;
  S.connected = !!(S.db.url && S.db.key);
  /* data-site="name" 같은 자리에 설정값 채우기 */
  document.addEventListener('DOMContentLoaded', () => document.querySelectorAll('[data-site]').forEach(el => { el.textContent = S[el.dataset.site] || ''; }));
})(window.SITE);
