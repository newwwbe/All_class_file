package com.knu.psh47;

import android.os.Bundle;
import android.app.Activity;

//박상훈#47-테이블레이아웃2: 3행 4열 표 (stretchColumns, layout_span, layout_column, gravity)
// 화면 구성(XML)만 보는 예제라 버튼·클릭 코드가 없음. main.xml을 화면에 띄우기만 한다.
public class PSH47 extends Activity {

    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.main);
    }
}
