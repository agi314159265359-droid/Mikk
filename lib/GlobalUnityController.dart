import 'package:flutter/cupertino.dart';
import 'package:flutter_unity_widget/flutter_unity_widget.dart';

class GlobalUnityController {
  static final GlobalUnityController _instance = GlobalUnityController._internal();
  factory GlobalUnityController() => _instance;
  GlobalUnityController._internal();

  UnityWidgetController? controller;
  Widget? _unityWidget;
  bool _isVisible = true;



  String _avatarUrl = "";
  String _roomName = "";
  int counter = 0;


  void setAvatarUrl(String url) {
    _avatarUrl = url;
  }

  String get avatarUrl => _avatarUrl;

  void setRoomName(String name){
    _roomName = name;
  }

  String get roomName => _roomName;

  Widget getUnityWidget({Function(UnityWidgetController)? onCreated}) {
    _unityWidget ??= UnityWidget(
      onUnityCreated: (controller) {
        this.controller = controller;
        if (onCreated != null) onCreated(controller);
      },
      onUnityMessage: onUnityMessage,

      fullscreen: true,
    );
    return _unityWidget!;
  }

  bool get isVisible => _isVisible;




  void showUnity() {
    _isVisible = true;
  }

  void hideUnity() {
    _isVisible = false;
  }

  void pauseUnity() {
    controller?.pause();

  }

  void resumeUnity() {
    controller?.resume();
    if(counter > 1) {
      startUnityOperation();
    }



  }


  void increment() {
    counter++;
  }







  void onUnityMessage(message) {
    if(message == "StartScreen" && counter <= 1){
      increment();
      startUnityOperation();
    }

  }

  void startUnityOperation() async {
    GlobalUnityController().controller?.postMessage("CreateRoomMenu", "obtainNewSlide", _roomName);
    GlobalUnityController().controller?.postMessage("CreateRoomMenu", "obtainNewUrl", _avatarUrl);
    await Future.delayed(const Duration(seconds: 1));
    GlobalUnityController().controller?.postMessage("NetworkHudCanvas", "StartFlutterScreen", "");
  }




}







/*


class GlobalUnityController {
  static final GlobalUnityController _instance = GlobalUnityController._internal();
  factory GlobalUnityController() => _instance;
  GlobalUnityController._internal();

  UnityWidgetController? controller;
  Widget? _unityWidget;
  bool _isVisible = true;

  String _avatarUrl = "";
  String _roomName = "";
  void setAvatarUrl(String url) {
    _avatarUrl = url;
  }

  String get avatarUrl => _avatarUrl;

  void setRoomName(String name){
    _roomName = name;
  }

  String get roomName => _roomName;

  Widget getUnityWidget({Function(UnityWidgetController)? onCreated}) {
    _unityWidget ??= UnityWidget(
      onUnityCreated: (controller) {
        this.controller = controller;
        if (onCreated != null) onCreated(controller);
      },
      onUnityMessage: onUnityMessage,

      fullscreen: true,
    );
    return _unityWidget!;
  }

  bool get isVisible => _isVisible;

  void showUnity() {
    _isVisible = true;
  }

  void hideUnity() {
    _isVisible = false;
  }

  void pauseUnity() {
    controller?.pause();
  }

  void resumeUnity(bool isStart) {
    controller?.resume();
    if(isStart){
      StartUnityOperation();
    } else {
      //do nothing
    }
  }





  void onUnityMessage(message) {



  }

  void StartUnityOperation() async {
    GlobalUnityController().controller?.postMessage("CreateRoomMenu", "getroomname", "ava");
    GlobalUnityController().controller?.postMessage("CreateRoomMenu", "getavatarurl", _avatarUrl);
    await Future.delayed(Duration(seconds: 2));
    GlobalUnityController().controller?.postMessage("NetworkHudCanvas", "StartFlutterScreen", "");

  }
*/




