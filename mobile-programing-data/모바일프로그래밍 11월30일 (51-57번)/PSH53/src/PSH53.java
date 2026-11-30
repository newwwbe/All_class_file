package com.knu.psh53;

import android.os.Bundle;
import android.app.Activity;
import android.view.Menu;
import android.view.View;
import android.view.View.OnClickListener;
import android.widget.Button;
import android.widget.TextView;

public class PSH53 extends Activity implements OnClickListener {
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
		String tmp;
		int a[][]=new int[2][3];
		int s, t, y;
		tmp="";
		s=0;
		a[0][0]=10;
		a[0][1]=20;
		a[0][2]=30;
		a[1][0]=40;
		a[1][1]=50;
		a[1][2]=60;
		for(t=0;t<=1;t++)		//바깥 For문-행의 첨자가 0부터 1까지
			for(y=0;y<3;y++)	//안쪽For문-열의 첨자가 0부터 2까지 반복
				s=s+a[t][y];	//2차원 배열의 누적합 계산식
		tmp=String.valueOf(s);
		b_T.setText(tmp);
		
	}

	

}
