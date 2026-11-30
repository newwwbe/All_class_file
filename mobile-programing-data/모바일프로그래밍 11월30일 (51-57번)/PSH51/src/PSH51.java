package com.knu.psh51;

import android.os.Bundle;
import android.app.Activity;
import android.view.Menu;
import android.view.View;
import android.view.View.OnClickListener;
import android.widget.Button;
import android.widget.TextView;

public class PSH51 extends Activity implements OnClickListener {
	Button a_B;
	TextView b_T;	//(1) 객체변수선언
	protected void onCreate(Bundle savedInstanceState) {
		super.onCreate(savedInstanceState);
		setContentView(R.layout.main);
		//(2) XML의 ID와 선언된 객체변수를 연결한다.
		a_B=(Button) findViewById(R.id.a_btn);		//저장 후 캐스팅연산자 클릭
		b_T=(TextView) findViewById(R.id.b_txt);
		//(3) 위젯 중에서 버튼이 존재할 경우에는 클릭리스너를 구현한다.
		a_B.setOnClickListener(this);		//마지막줄 구현허용 누르기	구현되지 않은 메소드 추가
	}
	public void onClick(View arg0) {
		String tmp;		//출력값을 TextView에 전달용
		int a[]=new int[4];		//원소갯수가 4개인 정수형 배열선언
		int s;		//정수형 변수선언, 배열합 저장용
		tmp ="";		//무조건 문자열은 NULL값으로 초기화
		s=0;
		a[0]=10;		//첫번째 배열은 첨자가 0부터 시작한다.
		a[1]=20;
		a[2]=30;
		a[3]=40;		//배열의 첨자는 0부터 크기 -1(4-1)까지 붙인다.
		s=a[0]+a[1]+a[2]+a[3];
		//출력용 위젯인 TextView는 문자열만 인식하므로 정수결과를 문자열로 변환해줘야한다. (b_T.setText(s)는 실행 오류)
		tmp=String.valueOf(s);	//정수=> 문자(변환)
		b_T.setText(tmp);
		
		
	}

}
