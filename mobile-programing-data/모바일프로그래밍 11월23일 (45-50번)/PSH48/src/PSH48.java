package com.knu.psh48;

import android.os.Bundle;
import android.app.Activity;
import android.view.View;
import android.view.View.OnClickListener;
import android.widget.Button;
import android.widget.TextView;

//박상훈#48-for문: 1부터 100까지의 합을 계산하는 앱
public class PSH48 extends Activity implements OnClickListener {

    // 1단계: 객체변수 선언
    // 풍선 도움말에서 "클래스를 창출합니다"가 아니라 android.widget.Button / TextView(위젯)를 골라야 함
    Button a_B;
    TextView b_T;

    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.main);

        // 2단계: 객체변수와 id 연결
        a_B = (Button) findViewById(R.id.a_btn);
        b_T = (TextView) findViewById(R.id.b_txt);

        // 3단계: 버튼이 존재하면 setOnClickListener
        //   OnClickListener는 목록 맨 마지막 것, 클래스 붉은 줄은 1번 해결책(onClick 추가)
        a_B.setOnClickListener(this);
    }

    // 4단계: 버튼 클릭 시 실행할 코드
    public void onClick(View arg0) {
        String temp = "";   // 실행 결과를 XML의 텍스트뷰에 전달하기 위한 문자열 변수
        int x;              // 반복문에 사용할 변수 (for문이 초기값을 넣어주니 초기화 안 해도 됨)
        int y = 0;          // 누적합을 저장할 변수 → 안전하게 0으로 초기화

        // for (초기값; 조건식; 증감식) → 콜론(:)이 아니라 세미콜론(;)
        // x는 1부터, 100보다 작거나 같을 때까지, 1씩 증가하며 반복
        for (x = 1; x <= 100; x++) {    // 한 줄이라 중괄호는 생략 가능하지만 습관적으로 묶어준다
            y = y + x;                  // 누적식: 이전 합 + 현재 x
        }

        // 텍스트뷰는 숫자를 모른다 → 숫자를 그대로 넣으면 실행(런타임) 오류
        // 계산 결과인 숫자를 문자로 변환해서 전달
        temp = String.valueOf(y);
        b_T.setText(temp);  // 결과: 5050
    }
}
