package com.knu.psh39;

import android.os.Bundle;
import android.app.Activity;
import android.view.View;
import android.view.View.OnClickListener;
import android.widget.Button;
import android.widget.EditText;
import android.widget.TextView;

//박상훈#39-switch~case문 ATM 메뉴
// 정수 1개를 입력받아 해당 메뉴(1.입금 2.출금 3.이체 4.현금서비스)를 출력하는 앱
// 여러 개 중 하나를 선택할 때는 if~else보다 switch~case가 좋다 (자판기, ATM 메뉴처럼)
public class PSH39 extends Activity implements OnClickListener {

    // 1단계: 객체변수 선언 (a는 에디트, b는 버튼, c는 텍스트 → 약속해두면 안 틀린다)
    EditText a_E;
    Button b_B;
    TextView c_T;

    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.main);

        // 2단계: 객체변수와 위젯 id 연결 + 형변환 연산자
        a_E = (EditText) findViewById(R.id.a_edt);
        b_B = (Button) findViewById(R.id.b_btn);
        c_T = (TextView) findViewById(R.id.c_txt);

        // 3단계: 버튼 클릭 리스너 (붉은 줄 → 맨 마지막 해결책, 클래스 붉은 줄 → 1번)
        b_B.setOnClickListener(this);
    }

    // 4단계: 버튼 클릭 시 실행할 코드
    public void onClick(View arg0) {
        String temp = "";   // 입력값을 가져오는 문자열 변수 (널 문자로 초기화)
        int x;              // 입력값을 정수로 변환해 저장하는 변수

        // ① 입력값 → 문자열 (getT까지만 치고 Ctrl+Space, 점 찍고 toString 엔터)
        //    기말고사 모든 문제의 시작점
        temp = a_E.getText().toString();

        // ② 문자 → 정수 (연산 처리를 위해. switch 괄호 안에는 정수값이 들어가야 함)
        x = Integer.parseInt(temp);

        // ③ switch~case: 괄호 안에는 조건식이 아니라 정수값 → temp가 아니라 x
        //    case 옆은 세미콜론(;)이 아니라 콜론(:) — 한 학기 코드 중 유일하게 콜론
        switch (x) {
        case 1:
            temp = "입금";
            break;      // break를 만나면 switch 블록 { } 을 빠져나간다
        case 2:
            temp = "출금";
            break;
        case 3:
            temp = "이체";
            break;
        case 4:
            temp = "현금서비스";
            break;
        default:        // 1~4 이외의 수를 입력한 경우. default는 콜론을 바로 붙임
            temp = "입력 오류";
            // 맨 마지막은 break 생략 가능 (미끄러져도 어차피 끝)
        }
        // [실수 체험] break를 빼면 1을 넣어도 2,3,4,default까지 계속 미끄러져서
        //            항상 "입력 오류"가 출력된다 (눈썰매가 브레이크 없이 내려가듯)

        // ④ 출력
        c_T.setText(temp);
    }
}
