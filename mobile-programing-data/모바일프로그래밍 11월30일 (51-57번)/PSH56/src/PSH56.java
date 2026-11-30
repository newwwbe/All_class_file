package com.knu.psh56;

import android.os.Bundle;
import android.app.Activity;
import android.view.Menu;
import android.view.View;
import android.view.View.OnClickListener;
import android.widget.Button;
import android.widget.TextView;

public class PSH56 extends Activity implements OnClickListener {
	Button a_B;
	TextView b_T;
	
	protected void onCreate(Bundle savedInstanceState) {
		super.onCreate(savedInstanceState);
		setContentView(R.layout.main);
		a_B=(Button) findViewById(R.id.a_btn);
		b_T=(TextView) findViewById(R.id.b_txt);
		a_B.setOnClickListener(this);
	}


	public void onClick(View arg0) {
		abc(10);		//사용자정의메소드 호출(매개변수 1개를 가지고)
	}


	private void abc(int i) {		//사용자정의메소드 정의부
						//호출부에서 전달된 매개변수 10을 정의부에서는 변수 i가 받는다.
		String tmp;		//문자열 변수선언
		int x,y;		//정수형 변수선언, 지역변수=> abc() 메소드 내에서만 유효
		tmp="";
		y=0;
		for(x=1;x<=i;x++)	//x는 1부터 호출부에서 전달받은 i값인 10까지 1씩 반복
			y=y+x;
		tmp=String.valueOf(y);	//계산결과를 저장한 y값을 문자열로 변환
		b_T.setText("1~"+i+"까지의 합="+tmp+"입니다");
		
		
	}

}
