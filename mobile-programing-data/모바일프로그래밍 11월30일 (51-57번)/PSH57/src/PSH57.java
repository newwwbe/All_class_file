package com.knu.psh57;

import android.os.Bundle;
import android.app.Activity;
import android.view.Menu;
import android.view.View;
import android.view.View.OnClickListener;
import android.widget.Button;
import android.widget.TextView;

public class PSH57 extends Activity implements OnClickListener {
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
		abc(10,20);	//사용자정의메소드 호출부(매개변수 2개를 가지고)
		
	}

	private void abc(int i, int j) {
		//호출부에서 전달받은 10과 20은 지역변수 i와 j가 받는다.
		String tmp;
		int s;
		tmp="";
		s=0;
		s=i+j;	//매개변수로 전달받은 값을 더하기
		tmp=String.format("%d+%d는 %d입니다.", i,j,s);
		b_T.setText(tmp);
		
	}


}
