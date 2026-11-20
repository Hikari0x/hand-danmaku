/**
 * 应用入口壳
 * 只负责 Navigation 宿主与首页内容挂载，不放任何业务逻辑。
 * 首页内容来自 features/ 下的业务模块，路由目的地由 router_map.json 路由表解析。
 */
import { AppTheme } from '../core/theme/AppTheme';
import { DanmakuEdit } from '../features/danmaku/pages/DanmakuEdit';

@Entry
@Component
struct Index {
  pathStack: NavPathStack = new NavPathStack();

  build() {
    Navigation(this.pathStack) {
      DanmakuEdit({ editStack: this.pathStack })
    }
    .mode(NavigationMode.Stack)
    .hideTitleBar(true)
    .backgroundColor(AppTheme.pageBg)
  }
}
