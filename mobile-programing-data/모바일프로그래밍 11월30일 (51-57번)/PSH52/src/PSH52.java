package com.knu.psh52;

import android.os.Bundle;
import android.app.Activity;
import android.view.Menu;
import android.view.View;
import android.view.View.OnClickListener;
import android.widget.Button;
import android.widget.TextView;

public class PSH52 extends Activity implements OnClickListener {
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
		int[] a=new int[10];	//1차원 배열선언
		int s;
		int x;
		tmp="";
		s=0;
		a[0]=10;	//배열첨자는 0부터 시작한다.
		a[1]=20;
		a[2]=30;
		a[3]=40;
		a[4]=50;
		a[5]=60;
		a[6]=70;
		a[7]=80;
		a[8]=90;
		a[9]=100;	//배열첨자는 n-1(10-1=9)까지 붙인다.
		for(x=0;x<10;x++)	//배열의 첨자는 0부터 9까지 반복된다.
			s=s+a[x];	//배열의 누적합 계산식
		tmp=String.valueOf(s);	//계산값(정수)=>문자(변환)
		b_T.setText("배열합="+tmp);
	}

	

}
