import QtQuick
import Quickshell
import qs.modules.common
import qs.modules.nativeWorkspacesBridge
ShellRoot {
 NativeWorkspacesBridge { }
 QtObject { id: fakeMonitor; property string name: 'TEST'; property var activeWorkspace: ({id:14}); }
 OmarchyWorkspaceModel { id: fixture; monitor: fakeMonitor; requestedCount: 7 }
 Timer { interval: 4000; running: true; onTriggered: {
  function check(ok, message) { if (!ok) throw new Error(message); }
  check(fixture.ids[0] === 11 && fixture.activeIndex === 3 && fixture.shownCount === 7, 'monitor block14');
  fakeMonitor.activeWorkspace = {id:20};
  check(fixture.shownCount === 10 && fixture.activeIndex === 9, 'active20 never clamped');
  fixture.blocks = {TEST:0};
  check(fixture.ids.includes(20) && fixture.ids[fixture.activeIndex] === 20, 'guest active represented');
  check(fixture.iconFor({}) === '', 'empty class numeral fallback');
  const unknown = fixture.iconFor({class:'NOT_A_REAL_APP_94398'});
  console.log('UNKNOWN_ICON_FALLBACK', unknown || 'numeral');
  console.log('WORKSPACES_MODEL_PASS'); Qt.quit();
 } }
}
