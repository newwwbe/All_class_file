package com.knu.psh40;

import android.os.Bundle;
import android.app.Activity;
import android.view.View;
import android.view.View.OnClickListener;
import android.widget.Button;
import android.widget.EditText;
import android.widget.TextView;

//박상훈#40-두 개의 버튼(더하기, 빼기)으로 계산 결과 출력 (간이 계산기)
// 지난주 마지막 문제(디자인만 했던 것)를 이어서 개선. 버튼 2개 → switch~case로 어느 버튼인지 구별
public class PSH40 extends Activity implements OnClickListener {

    // 1단계: 객체변수 5개 선언 (EditText 2, Button 2, TextView 1)
    EditText a_E, b_E;
    Button c_B, d_B;
    TextView e_T;

    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.main);

        // 2단계: 객체변수와 위젯 id 연결 + 형변환 연산자 (5개 모두)
        // 복사·붙여넣기 할 때 Button을 TextView로 잘못 쓰지 않게 주의
        a_E = (EditText) findViewById(R.id.a_edt);
        b_E = (EditText) findViewById(R.id.b_edt);
        c_B = (Button) findViewById(R.id.c_btn);
        d_B = (Button) findViewById(R.id.d_btn);
        e_T = (TextView) findViewById(R.id.e_txt);

        // 3단계: 버튼이 여러 개일 경우에는 모든 버튼에 대해 클릭 리스너를 설정
        c_B.setOnClickListener(this);
        d_B.setOnClickListener(this);
    }

    // 4단계: 버튼이 클릭된 경우 호출될 메소드 (onCreate는 연결만, 작업은 모두 onClick에서)
    // 여러 개의 버튼 중 어느 버튼이 클릭되었는지는 arg0(아규먼트 제로)이 가지고 있다
    public void onClick(View arg0) {
        String temp = "";   // 입력값 저장용 (문자열은 쓰레기값 방지로 습관적으로 초기화)
        int x, y;           // 첫 번째 수, 두 번째 수 (나중에 값을 넣으니 초기화 안 해도 됨)
        int z = 0;          // 계산 결과 저장용

        // 첫 번째 값을 문자열 변수에 대입 → 계산하기 위해 정수로 변환
        temp = a_E.getText().toString();
        x = Integer.parseInt(temp);

        // 두 번째 값 (temp 재사용)
        temp = b_E.getText().toString();
        y = Integer.parseInt(temp);

        // 더하기/빼기 중 어느 버튼이 클릭됐는지 판단
        // switch 괄호에는 정수값 → 클릭된 버튼의 id (arg0.getId(), getI까지 치고 Ctrl+Space)
        // case에는 R.id.버튼id (객체변수 이름 c_B가 아니라 R.id.c_btn)
        switch (arg0.getId()) {
        case R.id.c_btn:    // 더하기 버튼이 클릭된 경우
            z = x + y;      // 더하기 연산
            break;
        case R.id.d_btn:    // 빼기 버튼이 클릭된 경우
            z = x - y;      // 빼기 연산
            break;
        // 버튼이 2개뿐이라 default는 생략 가능 (2개 중 하나라 if~else로 써도 됨)
        }

        // e_T.setText(z);   // 실수! 출력용 위젯에는 정수를 바로 전달할 수 없다 → 형 불일치로 실행 오류
        // TextView에 전달하기 전에 계산(연산)된 정수값을 문자로 변환해야 한다
        temp = String.valueOf(z);   // 정수 → 문자열 (valueOf의 v는 소문자)
        e_T.setText("계산된 결과는 " + temp + "입니다.");
    }
}
