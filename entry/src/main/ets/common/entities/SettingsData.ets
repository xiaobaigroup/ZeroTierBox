
export class SettingsData {
  styles: number;  // 样式 0为标题 1为开关 2为普通行
  title: string;
  subtitle: string;
  value: boolean;
  constructor(
    styles: number,
    title: string,
    subtitle: string,
    value: boolean  = false
  )
  {
    this.styles = styles;
    this.title = title;
    this.subtitle = subtitle;
    this.value = value
  }

}