import 'package:flutter/services.dart';

class UsNumberTextInputFormatterUtil extends TextInputFormatter {
  static const defaultDouble = 0.001;
  ///允许的小数位数，-1代表不限制位数
  int digit;
  UsNumberTextInputFormatterUtil({this.digit=-1});
  static double strToFloat(String str, [double defaultValue = defaultDouble]) {
    try {
      return double.parse(str);
    } catch (e) {
      return defaultValue;
    }
  }
  ///获取目前的小数位数
  static int getValueDigit(String value){
    if(value.contains(".")){
      return value.split(".")[1].length;
    }else{
      return -1;
    }
  }


  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    String value = newValue.text;
    int selectionIndex = newValue.selection.end;
    if (value == ".") {
      value = "0.";
      selectionIndex++;
    } else if(value=="-"){
      value = "-";
      selectionIndex++;
    }else if (value != "" &&
        value != defaultDouble.toString() &&
        strToFloat(value, defaultDouble) == defaultDouble ||
        getValueDigit(value) > digit) {
      value = oldValue.text;
      selectionIndex = oldValue.selection.end;
    }
    return new TextEditingValue(
      text: value,
      selection: new TextSelection.collapsed(offset: selectionIndex),
    );
  }
}

class MoneyTextInputFormatter extends TextInputFormatter{
  final int maxLength;
  MoneyTextInputFormatter({this.maxLength = 2});
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    // TODO: implement formatEditUpdate

    String newvalueText=newValue.text;

    if(newvalueText=="."){
      //第一个数为.
      newvalueText="0.";

    } else if(newvalueText.contains(".")){
      if(newvalueText.lastIndexOf(".")!=newvalueText.indexOf(".")){
        //输入了2个小数点
        newvalueText=  newvalueText.substring(0,newvalueText.lastIndexOf('.'));
      }else if(newvalueText.length-1-newvalueText.indexOf(".")>maxLength){
        //输入了1个小数点 小数点后两位
        newvalueText=newvalueText.substring(0,newvalueText.indexOf(".")+(maxLength + 1));
      }
    }

    return TextEditingValue(
      text: newvalueText,
      selection: new TextSelection.collapsed(offset: newvalueText.length),
    );
  }

}