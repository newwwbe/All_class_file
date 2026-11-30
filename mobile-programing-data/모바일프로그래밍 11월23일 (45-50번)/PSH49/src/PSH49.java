package com.knu.psh49;

import android.os.Bundle;
import android.app.Activity;
import android.view.View;
import android.view.View.OnClickListener;
import android.widget.Button;
import android.widget.TextView;

//박상훈#49-while문: 1부터 100까지 홀수합과 짝수합을 각각 출력하는 앱 (반복문 2번)
public class PSH49 extends Activity implements OnClickListener {

    // 1단계: 객체변수 선언 (XML id 3개 → 객체변수 3개)
    Button a_B;
    TextView b_T, c_T;

    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.main);

        // 2단계: 객체변수와 id 연결
        a_B = (Button) findViewById(R.id.a_btn);
        b_T = (TextView) findViewById(R.id.b_txt);
        c_T = (TextView) findViewById(R.id.c_txt);

        // 3단계: 버튼이 존재하면 setOnClickListener
        a_B.setOnClickListener(this);
    }

    // 4단계: 버튼이 1개라 arg0으로 구별할 필요 없이 바로 코드 작성
    public void onClick(View arg0) {
        String temp1 = "", temp2 = "";  // 홀수합, 짝수합 출력용 (출력이 2개라 일부러 따로)
        int x;          // while문용 변수 (아래에서 값을 넣으니 초기화 안 해도 됨)
        int y = 0;      // 홀수합 계산용
        int z = 0;      // 짝수합 계산용

        // [홀수합] while문은 시작값을 while문 밖에서 먼저 초기화한다
        x = 1;
        while (x <= 100) {      // x가 100보다 작거나 같은 동안만 반복
            y = y + x;          // 홀수합 누적식
            x = x + 2;          // 증감식은 반드시 while문 안(중괄호 사이)에! 1 다음 홀수는 3이니 +2
        }
        // 1, 3, 5 ... 99까지 더하고 x가 101이 되는 순간 조건이 거짓 → 빠져나온다

        // [짝수합] 이전 문장에서 x 값이 101이 되었으므로
        //   짝수합을 계산하기 위해 시작값을 0으로 초기화한다
        //   (안 하면 x=101에서 바로 빠져나와 짝수합이 0 → 논리 오류)
        x = 0;
        while (x < 101) {       // x <= 100 과 같은 뜻
            z = z + x;          // 짝수합 누적식
            x = x + 2;          // 짝수도 2씩 증가 (x++가 아니라 x = x + 2)
        }

        // 텍스트뷰는 문자밖에 모르니 숫자 → 문자로 변환
        temp1 = String.valueOf(y);
        temp2 = String.valueOf(z);

        // 문자열 + 문자열 변수 → 두 문자열이 풀로 붙이듯 이어진다
        // (숫자만 덜렁 나오면 무슨 합인지 모르니 설명을 붙여준다)
        b_T.setText("홀수합은 " + temp1);   // 홀수합은 2500
        c_T.setText("짝수합은 " + temp2);   // 짝수합은 2550
    }
}
