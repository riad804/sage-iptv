import 'package:flutter/material.dart';
import 'package:mobile/api_bloc/get_channels_bloc.dart';
import 'package:mobile/models/channels/channel_response.dart';
import 'package:mobile/repositories/Repositories.dart';
import 'package:mobile/utilities/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mobile/theme/Colors.dart' as Style;

import 'channel_grid.dart';
import 'channel_list.dart';

class HomeBody extends StatefulWidget {
  final String catId;
  final String token;
  HomeBody({Key key, @required this.catId, @required this.token}) : super(key: key);

  @override
  _HomeBodyState createState() => _HomeBodyState();
}

class _HomeBodyState extends State<HomeBody> {
  Repositories repositories = new Repositories();
  ChannelResponse channels;
  bool isLoading = true;

  @override
  void initState() {
    print(widget.catId);
    // channelsBloc..drainStream();
    // channelsBloc..getChannels(widget.token, widget.catId);

    repositories.getChannels(widget.token, widget.catId).then((value) {
      setState(() {
        this.channels = value;
        isLoading = false;
      });
    }).catchError((onError) {
      Constants.showToast(context, onError.toString());
      setState(() {
        isLoading = false;
      });
    });
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
    // channelsBloc.drainStream();
    // channelsBloc.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<bool>(
        future: _getIsList(),
        builder: (BuildContext context, AsyncSnapshot<bool> snap) {
          return isLoading ? _buildLoadingWidget()
              : _buildChannelsWidget(snap);
          // return StreamBuilder<ChannelResponse>(
          //   stream: channelsBloc.subject.stream,
          //   builder: (context, AsyncSnapshot<ChannelResponse> snapshot) {
          //     if (snapshot.hasData) {
          //       if (snapshot.data.error != null &&
          //           snapshot.data.error.length > 0) {
          //         print(snapshot.data.error);
          //         return Container();
          //       }
          //       // when result success
          //       if (snap.hasData && snap.data) {
          //         return ChannelList(
          //           channels: snapshot.data,
          //         );
          //       } else {
          //         return ChannelGrid(
          //           channels: snapshot.data,
          //         );
          //       }
          //     } else if (snapshot.hasError) {
          //       print(snapshot.hasError);
          //       return Container();
          //     } else {
          //       return _buildLoadingWidget();
          //     }
          //   },
          // );
        },
      ),
    );
  }

  Future<bool> _getIsList() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getBool(Constants.IS_LIST_GRID);
  }

  Widget _buildChannelsWidget(snap) {
    if (snap.hasData && snap.data) {
      return ChannelList(
        channels: channels,
      );
    } else {
      return ChannelGrid(
        channels: channels,
      );
    }
  }

  Widget _buildLoadingWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          SizedBox(
            height: 25.0,
            width: 25.0,
            child: CircularProgressIndicator(
              valueColor:
                  AlwaysStoppedAnimation<Color>(Style.Colors.primaryColor),
              strokeWidth: 4.0,
            ),
          )
        ],
      ),
    );
  }
}
