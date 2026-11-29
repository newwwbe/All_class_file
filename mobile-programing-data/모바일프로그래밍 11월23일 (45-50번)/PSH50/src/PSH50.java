package com.knu.psh50;

import android.os.Bundle;
import android.app.Activity;
import android.view.View;
import android.view.View.OnClickListener;
import android.widget.Button;
import android.widget.TextView;

//박상훈#50-1부터 100까지 홀수합과 짝수합을 계산하는 앱 (반복문은 한 번만 사용)
// 48번(for로 합) + 49번(홀짝합)을 섞은 응용
public class PSH50 extends Activity implements OnClickListener {

    // 1단계: 객체변수 선언
    Button a_B;
    TextView b_T;

    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.main);

        // 2단계: 객체변수와 id 연결
        a_B = (Button) findViewById(R.id.a_btn);
        b_T = (TextView) findViewById(R.id.b_txt);

        // 3단계: 버튼이 존재하면 무조건 setOnClickListener
        a_B.setOnClickListener(this);
    }

    // 4단계: 버튼 클릭 시 실행할 코드
    public void onClick(View arg0) {
        String temp = "";   // 실행 결과 전달용
        int x;              // 반복문용
        int y = 0;          // 홀수합 저장
        int z = 0;          // 짝수합 저장

        // 반복문은 딱 한 번: x는 1부터 100까지 1씩 증가
        // 1이면 홀수, 2면 짝수... 들어올 때마다 홀수인지 물어보고 왼쪽(y)/오른쪽(z)으로 나눠 담는다
        for (x = 1; x <= 100; x++) {
            if (x % 2 == 1)     // 2로 나눈 나머지가 1이면 홀수
                y = y + x;      // 홀수 누적
            else                // 홀수가 아니면 짝수밖에 없다
                z = z + x;      // 짝수 누적
            // 참/거짓 문장이 각각 한 줄이라 중괄호 생략 (넣어도 됨)
        }

        // String.format(): C언어 printf와 유사하게, 주어진 문자열 형식으로 문자열 변수에 대입하는 메소드 (38번)
        //   %d가 2개면 뒤의 변수도 2개 (순서대로 y, z), \n 은 줄바꿈
        //   + 연산자로 여러 번 붙이는 것보다 훨씬 깔끔 (작년 선배들은 + 를 여러 개 써서 복잡하게 씀)
        temp = String.format("1부터 100까지의 홀수합은 %d이고,\n짝수합은 %d입니다.", y, z);

        // 형식을 미리 temp에 만들어 놨으니 바로 출력
        b_T.setText(temp);
    }
}
