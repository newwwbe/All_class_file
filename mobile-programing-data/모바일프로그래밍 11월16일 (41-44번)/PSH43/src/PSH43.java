package com.knu.psh43;

import android.os.Bundle;
import android.app.Activity;

//박상훈#43-프레임레이아웃 안에 리니어레이아웃 3개 중첩
// XML 코드에서만 visibility(visible / invisible)로 보이는 화면을 고르는 예제라 자바 코드는 화면만 띄운다.
// 화면2를 보고 싶으면 main.xml에서 화면1을 invisible, 화면2를 visible로 바꾸면 된다.
public class PSH43 extends Activity {

    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.main);
    }
}
