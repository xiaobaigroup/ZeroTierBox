import { fileIo, fileUri, picker } from "@kit.CoreFileKit";
import { Context } from "@ohos.arkui.UIContext";

export class FileUtils {

  static async openFile(context : Context): Promise<string | undefined>{
    let documentPicker = new picker.DocumentViewPicker(context);
    let documentSelectOptions = new picker.DocumentSelectOptions();
    documentSelectOptions.maxSelectNumber = 1;
    const result = await documentPicker.select(documentSelectOptions)
    const filePath = result.length > 0 ? result[0] : undefined;
    if(filePath != null){
      return  new fileUri.FileUri(filePath!).path
    }
    return null;
  }
}
export function uint8ArrayToHex(uint8Array: Uint8Array): string {
  const hexDigits = '0123456789abcdef';
  let hex = '';
  for (let i = 0; i < uint8Array.length; i++) {
    const byte = uint8Array[i];
    hex += hexDigits[(byte >> 4) & 0x0f] + hexDigits[byte & 0x0f];
  }
  return hex;
}