# 모바일프로그래밍 11/23 — 9장 프레임 레이아웃 복습 (예제 45)

| 번호 | 내용 | 위젯 |
|---|---|---|
| 45 | 프레임레이아웃 3번째 예제: 화면 2개를 버튼으로 왔다 갔다 (44번 축약, if~else) | FrameLayout, LinearLayout 2, TextView 2, Button 2 |

> 11주 차. 테이블 레이아웃 전에 시험에 나오는 프레임 레이아웃을 한 번 더 복습 (1교시).
> 렐러티브 레이아웃은 상대 좌표로 위젯을 배치하므로 시험 범위·실습에서 생략.

## 기말고사 방향
- 중간고사는 자바 소스 코드 중심, **기말고사는 화면 디자인(앱) 중심**
- 문제에 "프레임레이아웃을 쓰라"는 말은 없다 → **"3개의 독립된 화면으로 구성한 앱"이면 프레임레이아웃**
  - 선배들은 이걸 모르고 리니어레이아웃으로 작성해서 많이 틀림
- 시험 전주에 요약 정리를 해 주시지만 시간이 짧아 핵심만 다룸

## 45번 구조
```
프레임레이아웃 (외곽선, fill_parent, orientation 없음)
├─ 화면1 view1 (하늘색, vertical, visible)   : TextView "화면1",  Button a_btn "2번 화면으로"
└─ 화면2 view2 (핑크,   vertical, invisible) : TextView "화면2",  Button b_btn "화면1로"
```
- 화면1이 베이스로 깔리고 화면2가 그 위에 올라간다 (책 페이지처럼). 각 화면은 width·height 모두 fill
- 위젯이 여러 개인 리니어레이아웃은 orientation을 vertical/horizontal 중 하나로
- 레이아웃에 배경색을 주면 텍스트뷰는 투명처럼 글자만 보임
  - **배경색 = `background`, 글자색 = `textColor`** (색은 네이버 "색상 코드표"에서 복사)
- **레이아웃에도 식별자** (`view1`, `view2`): 화면 이름이 있어야 자바에서 그 화면으로 간다 (페이지 번호처럼)
- 시작 화면만 `visibility="visible"`, 나머지는 `invisible`
  - "두 번째 화면이 보이게 하시오" → 두 번째 화면의 visibility를 visible로

## 이클립스 팁
- `<` 다음 **Shift + L** → LinearLayout 자동완성
- 목록에서 스크롤로 골라 닫는 태그가 안 붙었거나 `</...>`가 기억 안 나면 → **Shift 누르고 `>`** 를 치면 닫는 태그가 자동으로 붙는다
- 프레임레이아웃 속 레이아웃에서는 맨 위에 width 대신 **gravity**가 먼저 나오니 주의 → width를 골라서 선택
- `@Override` 2개와 `onCreateOptionsMenu`는 제거, **모두 저장** 후 패키지 탐색기에 X 표시가 없는지 확인

## 자바 코드 루틴 (시험도 그대로)
1. 객체변수 선언
   - 버튼: `Button a_B, b_B;` → `android.widget.Button` (위젯 중의 버튼)
   - 레이아웃: `View v1, v2;` → `android.view.View` (리니어레이아웃의 상위 클래스가 View)
   - **선배들이 기말에서 실수를 많이 한 부분**
2. 객체변수와 id 연결: 버튼만 `(Button)` 형변환, View는 `findViewById`가 원래 View라 형변환 X
3. 버튼이 2개면 **둘 다** `setOnClickListener(this)` → 클래스 붉은 줄은 1번 해결책
4. `onClick(View arg0)`에서 `arg0.getId()`로 눌린 버튼 구별

## 44번(switch) vs 45번(if~else)
```java
if (arg0.getId() == R.id.a_btn) {     // 화면1의 버튼
    v2.setVisibility(View.VISIBLE);   // 2번 화면 보이기
    v1.setVisibility(View.INVISIBLE); // 1번 화면 숨기기
}
else {                                // 버튼이 2개뿐이라 조건 없이 else
    v1.setVisibility(View.VISIBLE);
    v2.setVisibility(View.INVISIBLE);
}
```
- switch~case(44번)로 해도 되고 if~else(45번)로 해도 된다. 조건문 복습 겸 if로 바꿔 봄
- **if 조건이 참일 때 수행할 문장이 2개 이상이면 중괄호 `{ }`로 묶는다** (수업 중 교수님이 일부러 빼먹고 지적 유도)
- `View.VISIBLE` / `View.INVISIBLE`: V 대문자, Ctrl+Space로 골라 쓰기
- XML에서는 `visibility`, 자바에서는 `setVisibility()`
- 그래픽 레이아웃으로는 화면 이동을 볼 수 없으니 에뮬레이터로 실행해서 확인

> 텍스트뷰 글자 크기는 강의에서 언급이 없어 기본값. 색은 "푸른(하늘)색 계통 / 핑크색 계통"만 언급되어 코드는 임의 지정.
