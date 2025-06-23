
@Observed
export class SettingsData {
  styles: number;  // 样式 0为标题 1为开关 2为菜单行 3为普通行 4为跳转行
  title: ResourceStr;
  subtitle: ResourceStr;
  options?: OptionItem[];

  value: string | number | boolean = ''
  constructor(
    styles: number,
    title: ResourceStr,
    subtitle: ResourceStr,
    value: string | boolean  = false
  )
  {
    this.styles = styles;
    this.title = title;
    this.subtitle = subtitle;
    this.value = value
  }

  bindOption(options: OptionItem[]){
    this.options = options
    return this
  }

}

export interface OptionItem{
  title: string | Resource
  value: string | number | boolean
}