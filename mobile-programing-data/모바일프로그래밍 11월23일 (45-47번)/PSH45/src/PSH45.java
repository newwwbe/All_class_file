package com.knu.psh45;

import android.os.Bundle;
import android.app.Activity;
import android.view.View;
import android.view.View.OnClickListener;
import android.widget.Button;

//박상훈#45-프레임레이아웃 복습: 화면 2개를 버튼으로 왔다 갔다 (44번 축약판)
// 44번은 switch~case, 45번은 if~else로 어느 버튼이 눌렸는지 구별
public class PSH45 extends Activity implements OnClickListener {

    // 1단계: 객체변수 선언
    // 위젯(버튼)에 대응되는 객체변수 → android.widget.Button
    Button a_B, b_B;
    // 레이아웃에 대응되는 객체변수 → android.view.View (대문자 V)
    // 리니어레이아웃의 상위 클래스가 View라서 View로 선언한다
    View v1, v2;

    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.main);

        // 2단계: 선언된 객체변수와 id 연결
        // 버튼만 형변환 연산자 (Button) 추가
        a_B = (Button) findViewById(R.id.a_btn);
        b_B = (Button) findViewById(R.id.b_btn);
        // findViewById는 원래 View를 돌려주니까 "내 거" → 형변환 필요 없음
        v1 = findViewById(R.id.view1);
        v2 = findViewById(R.id.view2);

        // 3단계: 버튼이 2개일 때는 모두 setOnClickListener
        a_B.setOnClickListener(this);
        b_B.setOnClickListener(this);
    }

    // 4단계: 버튼 클릭 시 동작. 어느 버튼이 눌렸는지(id)는 arg0이 가지고 있다
    public void onClick(View arg0) {
        // if문의 조건이 참일 때 수행할 문장이 2개 이상이면 반드시 중괄호 { } 로 묶는다
        if (arg0.getId() == R.id.a_btn) {     // 화면1의 버튼(2번 화면으로)이 눌렸으면
            v2.setVisibility(View.VISIBLE);   // 2번 화면 보이기
            v1.setVisibility(View.INVISIBLE); // 1번 화면 숨기기
        }
        else {                                // 버튼이 2개뿐이라 a_btn이 아니면 b_btn(화면1로)
            v1.setVisibility(View.VISIBLE);   // 1번 화면 보이기
            v2.setVisibility(View.INVISIBLE); // 2번 화면 숨기기
        }
    }
}
