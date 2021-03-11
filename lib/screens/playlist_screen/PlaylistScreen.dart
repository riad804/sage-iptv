import 'package:flutter/material.dart';
import 'package:mobile/api_bloc/get_playlist_bloc.dart';
import 'package:mobile/api_bloc/update_playlist_bloc.dart';
import 'package:mobile/models/playlist/playlist_response.dart';
import 'package:mobile/models/playlist/update_response.dart';
import 'package:mobile/repositories/Repositories.dart';
import 'package:mobile/screens/playlist_screen/widgets/vlc_player_widget.dart';
import 'package:mobile/theme/Colors.dart' as Style;
import 'package:mobile/utilities/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'widgets/input_edittext_field.dart';

class PlaylistScreen extends StatefulWidget {
  final BuildContext context;
  PlaylistScreen({Key key, this.context}) : super(key: key);

  @override
  _PlaylistScreenState createState() => _PlaylistScreenState();
}

class _PlaylistScreenState extends State<PlaylistScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = new GlobalKey<ScaffoldState>();
  Future<SharedPreferences> prefs = SharedPreferences.getInstance();

  String token;
  String playlistName, playlistUrl;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    prefs.then((value) {
      token = value.getString(Constants.USER_TOKEN);
      getPlaylistBloc..getPlayList(token);
    }).catchError((onError) {
      Constants.showToast(context, "You need to login to perform this action.");
    });
  }

  @override
  void dispose() {
    // TODO: implement dispose
    getPlaylistBloc..drainStream();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        backgroundColor: Style.Colors.primaryColor,
        centerTitle: true,
        title: Text("Manage Playlists"),
        actions: <Widget>[
          IconButton(
            icon: Icon(Icons.add),
            onPressed: () {
              _showAddPlaylistDialog();
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showAddPlaylistDialog();
        },
        backgroundColor: Style.Colors.primaryColor,
        child: Icon(
          Icons.add,
        ),
      ),
      body: StreamBuilder<PlayListResponse>(
        stream: getPlaylistBloc.subject.stream,
        builder: (context, AsyncSnapshot<PlayListResponse> snapshot) {
          if (snapshot.hasData) {
            if (snapshot.data.error != null && snapshot.data.error.length > 0) {
              return Container();
            }
            return ListView.builder(
              itemCount: snapshot.data.playList.lists.length,
              itemBuilder: (context, index) {
                var data = snapshot.data.playList.lists[index];
                return Card(
                  margin: EdgeInsets.only(left: 10, right: 10, top: 20),
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: ListTile(
                    leading: Icon(Icons.list),
                    title: Text(
                      data.listName,
                      style: TextStyle(
                        color: Style.Colors.primaryColor,
                        fontSize: 16,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    onTap: () {
                      _showOptionsPlaylistDialog(data);
                    },
                  ),
                );
              },
            );
          } else if (snapshot.hasError) {
            return Container();
          } else {
            return _buildLoadingWidget();
          }
        },
      ),
    );
  }

  Future<void> _showAddPlaylistDialog({Lists list}) async {
    if (list != null) {
      this.playlistName = list.listName;
      this.playlistUrl = list.listUrl;
    }
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Style.Colors.primaryColor,
          title: Text(
            list != null ? 'Update Playlist' : 'Add Playlist',
            style: TextStyle(
              color: Colors.white,
            ),
          ),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                InputEdittextField(
                  hintText: "Playlist name",
                  text: list != null ? list.listName : "",
                  icon: Icons.edit,
                  onChanged: (value) {
                    this.playlistName = value;
                  },
                ),
                SizedBox(
                  height: 20,
                ),
                InputEdittextField(
                  hintText: "Playlist url",
                  text: list != null ? list.listUrl : "",
                  icon: Icons.link,
                  onChanged: (value) {
                    this.playlistUrl = value;
                  },
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text(
                'Close',
                style: TextStyle(
                  color: Colors.white,
                ),
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text(
                'Save',
                style: TextStyle(
                  color: Colors.white,
                ),
              ),
              onPressed: () {
                if (list != null) {
                  _editPlayList(list);
                } else {
                  _addPlayList();
                }
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _showDeleteWarningDialog(Lists list) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Warning'),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text('Are you sure?'),
                Text('You want to delete ' + list.listName),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text('No'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text('Yes'),
              onPressed: () {
                _deletePlayList(list);
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _showOptionsPlaylistDialog(Lists list) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          // backgroundColor: Style.Colors.primaryColor,
          title: Text(
            list.listName,
            style: TextStyle(
              color: Colors.black,
            ),
          ),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                RaisedButton(
                  child: Text("EDIT"),
                  onPressed: () {
                    Navigator.of(context).pop();
                    _showAddPlaylistDialog(list: list);
                  },
                ),
                SizedBox(
                  height: 16,
                ),
                RaisedButton(
                  child: Text("REFRESH"),
                  onPressed: () async {
                    _onLoading();
                    final Repositories _repositories = Repositories();
                    UpdateResponse response = await _repositories.getPlaylistRefresh(token, list.listId);
                    if (response != null) {
                      if (response.error != null && response.error.length > 0) {
                        Constants.showToast(context, "Something went wrong, please try again later");
                      } else {
                        Constants.showToast(context, "Refreshed successfully");
                      }
                    } else {
                      Constants.showToast(context, "Something went wrong, please try again later");
                    }
                    // getPlaylistBloc..drainStream();
                    // getPlaylistBloc.getPlayList(token);
                    _onHideLoading();
                  },
                ),
                SizedBox(
                  height: 16,
                ),
                RaisedButton(
                  child: Text("DELETE"),
                  onPressed: () {
                    Navigator.of(context).pop();
                    _showDeleteWarningDialog(list);
                  },
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text(
                'Close',
                style: TextStyle(
                  color: Style.Colors.primaryColor,
                ),
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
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

  void _addPlayList() async {
    if (playlistName.isEmpty) {
      Constants.showToast(context, "Name field is required!");
    } else if (playlistUrl.isEmpty) {
      Constants.showToast(context, "Url field is required!");
    } else {
      _onLoading();
      Repositories repositories = new Repositories();
      repositories
          .getPlaylistAdd(token, playlistName, playlistUrl)
          .then((value) {
        if (value != null &&
            value.update != null &&
            value.update.status != null &&
            value.update.status == "success") {
          getPlaylistBloc..getPlayList(token);
          Navigator.of(context).pop();
          Constants.showToast(context, "Playlist added successfully!");
          setState(() {});
          _onHideLoading();
        } else {
          Constants.showToast(
              context, "Something went wrong, Please try again!");
          _onHideLoading();
        }
      }).catchError((onError) {
        Constants.showToast(context, onError.toString());
        _onHideLoading();
      });
    }
  }

  void _editPlayList(Lists list) async {
    if (playlistName.isEmpty) {
      Constants.showToast(context, "Name field is required!");
    } else if (playlistUrl.isEmpty) {
      Constants.showToast(context, "Url field is required!");
    } else {
      _onLoading();
      Repositories repositories = new Repositories();
      repositories
          .getPlaylistEdit(token, list.listId, playlistName, playlistUrl)
          .then((value) {
        if (value != null &&
            value.update != null &&
            value.update.status != null &&
            value.update.status == "success") {
          getPlaylistBloc..getPlayList(token);
          Navigator.of(context).pop();
          Constants.showToast(context, "Playlist update successfully!");
          setState(() {});
          _onHideLoading();
        } else {
          Constants.showToast(
              context, "Something went wrong, Please try again!");
          _onHideLoading();
        }
      }).catchError((onError) {
        Constants.showToast(context, onError.toString());
        _onHideLoading();
      });
    }
  }

  void _deletePlayList(Lists list) async {
    _onLoading();
    Repositories repositories = new Repositories();
    repositories.getPlaylistDelete(token, list.listId).then((value) {
      if (value != null &&
          value.update != null &&
          value.update.status != null &&
          value.update.status == "success") {
        getPlaylistBloc..getPlayList(token);
        Navigator.of(context).pop();
        Constants.showToast(context, "Playlist delete successfully!");
        setState(() {});
        _onHideLoading();
      } else {
        Constants.showToast(context, "Something went wrong, Please try again!");
        _onHideLoading();
      }
    }).catchError((onError) {
      Constants.showToast(context, onError.toString());
      _onHideLoading();
    });
  }

  void _onLoading() {
    showDialog(
      context: _scaffoldKey.currentState.context,
      barrierDismissible: false,
      builder: (_) => new SimpleDialog(
        title: Container(
          child: Center(
            child: new Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                new CircularProgressIndicator(),
                Padding(
                  padding: const EdgeInsets.only(top: 8.0, bottom: 10.0),
                  child: new Text("Loading"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _onHideLoading() {
    Navigator.pop(_scaffoldKey.currentState.context);
  }
}

// GridView.count(
// crossAxisCount: 2,
// children: List.generate(
// snapshot.data.playList.lists.length,
// (index) {
// var snapData = snapshot.data.playList.lists[index];
// return GestureDetector(
// // onLongPress: () {
// // },
// onTap: () {
// // Navigator.of(context).push(
// //   MaterialPageRoute(
// //     builder: (BuildContext context) {
// //       return VlcPlayerWidget(
// //         title: snapData.listName,
// //         url: snapData.listUrl,
// //       );
// //     },
// //   ),
// // );
// _showOptionsPlaylistDialog(
// snapshot.data.playList.lists[index]);
// },
// child: Padding(
// padding: EdgeInsets.only(
// left: 10,
// top: 10,
// right: 10,
// ),
// child: Card(
// elevation: 8,
// child: Column(
// mainAxisAlignment: MainAxisAlignment.center,
// children: [
// Icon(
// Icons.play_circle_outline,
// color: Style.Colors.primaryColor,
// size: 100,
// ),
// SizedBox(
// height: 20,
// ),
// Text(
// Uri.decodeComponent(snapData.listName),
// style: TextStyle(
// color: Style.Colors.primaryColor,
// ),
// ),
// ],
// ),
// ),
// ),
// );
// },
// ),
// );