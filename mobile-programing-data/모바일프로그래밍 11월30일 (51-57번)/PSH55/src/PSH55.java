package com.knu.psh55;

import android.os.Bundle;
import android.app.Activity;
import android.view.Menu;
import android.view.View;
import android.view.View.OnClickListener;
import android.widget.Button;
import android.widget.TextView;

public class PSH55 extends Activity implements OnClickListener {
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
			Print_Java();		//사용ㅈ아 정의 메소드 호출
}

	private void Print_Java() {
		b_T.setText("안녕하세요. 자바님!!");		
	}
	
}
