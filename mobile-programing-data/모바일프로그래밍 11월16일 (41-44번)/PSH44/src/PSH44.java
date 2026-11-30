package com.knu.psh44;

import android.os.Bundle;
import android.app.Activity;
import android.view.View;
import android.view.View.OnClickListener;
import android.widget.Button;

//박상훈#44-프레임레이아웃 3개 화면을 버튼으로 이동 (기말 고배점 문제)
// 화면1 → 화면2, 화면2 → 화면1 / 화면3, 화면3 → 화면1
public class PSH44 extends Activity implements OnClickListener {

    // 1단계: 객체변수 선언
    // ① 위젯(버튼)에 대응되는 객체변수
    Button a_B, b_B, c_B, d_B;
    // ② 레이아웃에 대응되는 객체변수 (이번에 새로 추가됨). View는 대문자 V
    View v1, v2, v3;

    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        // XML 화면을 뿌려준다 (XML에 문법 오류가 있으면 여기서 실행 오류)
        setContentView(R.layout.main);

        // 2단계: 객체변수와 id 연결
        // 버튼은 형변환 연산자 (Button) 필요
        a_B = (Button) findViewById(R.id.a_btn);
        b_B = (Button) findViewById(R.id.b_btn);
        c_B = (Button) findViewById(R.id.c_btn);
        d_B = (Button) findViewById(R.id.d_btn);

        // 레이아웃(View)은 형변환 연산자가 필요 없다 → findViewById가 원래 View를 돌려주니까 "내 거"
        v1 = findViewById(R.id.view1);
        v2 = findViewById(R.id.view2);
        v3 = findViewById(R.id.view3);

        // 3단계: 버튼이 존재하면 클릭했을 때의 동작을 정의 → 버튼마다 다 해줘야 한다
        a_B.setOnClickListener(this);
        b_B.setOnClickListener(this);
        c_B.setOnClickListener(this);
        d_B.setOnClickListener(this);
    }

    // 4단계: 버튼이 클릭된 경우 수행할 코드
    // 여러 버튼 중 어느 것이 클릭됐는지는 arg0으로 전달받음 → arg0.getId()로 버튼의 id를 가져온다
    // 4개 중 1개니까 switch~case
    //
    // [자바에서 화면 바꾸기] 뷰객체.setVisibility(View.VISIBLE)   → 화면을 보여줌
    //                       뷰객체.setVisibility(View.INVISIBLE) → 화면을 숨김
    //  - View, VISIBLE, INVISIBLE 모두 대문자. 직접 타이핑하지 말고 Ctrl+Space로 골라 쓰기
    //  - 위젯이 아니라 View 객체로 선언된 "레이아웃"을 대상으로 설정한다
    public void onClick(View arg0) {
        switch (arg0.getId()) {
        case R.id.a_btn:    // 1번 화면의 버튼(화면2로 가기)
            v2.setVisibility(View.VISIBLE);      // 2번 화면 활성화
            v1.setVisibility(View.INVISIBLE);    // 1번 화면 비활성화
            v3.setVisibility(View.INVISIBLE);    // 만약을 대비해 3번 화면도 비활성화
            break;          // case에는 break 반드시

        case R.id.b_btn:    // 2번 화면의 첫 번째 버튼(화면1로 가기)
            v1.setVisibility(View.VISIBLE);
            v2.setVisibility(View.INVISIBLE);
            v3.setVisibility(View.INVISIBLE);
            break;

        case R.id.c_btn:    // 2번 화면의 두 번째 버튼(화면3으로 가기)
            v3.setVisibility(View.VISIBLE);
            v1.setVisibility(View.INVISIBLE);
            v2.setVisibility(View.INVISIBLE);
            break;

        case R.id.d_btn:    // 3번 화면의 버튼(화면1로 가기)
            v1.setVisibility(View.VISIBLE);
            v2.setVisibility(View.INVISIBLE);
            v3.setVisibility(View.INVISIBLE);
            break;
        // 경우가 버튼 4개뿐이라 default는 생략 가능
        }
    }
}
