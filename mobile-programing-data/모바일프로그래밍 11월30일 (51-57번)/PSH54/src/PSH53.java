package com.knu.psh54;

import com.knu.psh54.R.id;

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
		String tmp1, tmp2;
		int[][] a=new int[1][2];	//1행2열의 2차원 배열선언
		int s, t, y;		//정수형 변수 선언
		double w;			//평균값 저장용
		s=0;				//합 초기화
		w=0.0;				//평균값 초기화
		a[0][0]=10;			//1행 1렬
		a[0][1]=20;
		for(t=0;t<1;t++)
			for(y=0;y<2;y++)
				s=s+a[t][y];//배열 누적합
		w=s/2.0;			//배열 평균값
		tmp1=String.format("2차원 배열의 합=%d\n", s);		//형식을 갖춘 문자열
		tmp2=String.valueOf(w);		//정수=> 문자로 변환
		b_T.setText(tmp1+"배열의 평균값="+tmp2);
	}


}
