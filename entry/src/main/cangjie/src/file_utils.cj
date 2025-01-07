/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
 
package ohos_app_cangjie_entry


/**
 * FileUtils类提供了文件和文件夹操作的工具方法。
 */
public class FileUtils {
    private var base64Str: String = ""

    private static var sInstance: FileUtils

    private var _objects: Map<String, Object> = HashMap<String, Object>()

    /**
     * 获取FileUtils的单例实例。
     * @return FileUtils的单例实例
     */
    public static func getInstance(): FileUtils {
        if (sInstance.isNone()) {
            sInstance = FileUtils()
        }
        return sInstance
    }

    private init() {
        println("FileUtils - FileUtils constructor")
    }

    /**
     * 根据键获取对象。
     * @param key 键
     * @return 对应的对象，如果不存在则返回null
     */
    public func getObject(key: String): Object {
        return _objects.get(key) ?? None
    }

    /**
     * 设置键值对。
     * @param key 键
     * @param objectClass 对象
     */
    public func setObject(key: String, objectClass: Object): Unit {
        _objects.put(key, objectClass)
    }

    /**
     * 创建文件。
     * @param path 文件的绝对路径及文件名
     * @return 文件描述符
     * @throws IOException 如果文件创建失败
     */
    public func createFile(path: String): Int64 {
        let file = File(path)
        if (!file.exists()) {
            file.createNewFile()
        }
        return Int64(File.getAttribute(file.toPath(), "basic:fd"))
    }

    /**
     * 删除文件。
     * @param path 文件的绝对路径及文件名
     */
    public func deleteFile(path: String): Unit {
        try {
            let file = File(path)
            if (file.exists()) {
                file.delete()
            }
        } catch (e: Exception) {
            println("FileUtils deleteFile Method has error, err msg=" + e.message)
        }
    }

    /**
     * 异步删除文件。
     * @param path 文件的绝对路径及文件名
     * @return 一个CompletableFuture对象，表示异步操作
     */
    public func deleteFileAsync(path: String): CompletableFuture<Void> {
        return CompletableFuture.runAsync(new Runnable { 
            func run(): Unit {
                try {
                    let file = File(path)
                    if (file.exists()) {
                        file.delete()
                    }
                } catch (e: Exception) {
                    throw Exception()
                }
            }
        })
    }

    /**
     * 同步删除文件目录。必须保证文件夹里面没有文件。
     * @param path 待删除目录的绝对路径
     */
    public func deleteFolderSync(path: String): Unit {
        if (existFolder(path)) {
            try {
                File.delete(Paths.get(path, []))
            } catch (e: IOException) {
                e.printStackTrace()
            }
        }
    }

    /**
     * 异步删除文件目录。必须保证文件夹里面没有文件。
     * @param path 待删除目录的绝对路径
     * @param deleteComplete 删除成功后的回调
     * @param deleteError 删除失败后的回调
     */
    public func deleteFolderAsync(path: String, deleteComplete: Runnable, deleteError: Runnable): Unit {
        if (existFolder(path)) {
            CompletableFuture.runAsync(new Runnable { 
                func run(): Unit {
                    try {
                        File.delete(Paths.get(path, []))
                        deleteComplete.run()
                    } catch (e: IOException) {
                        deleteError.run()
                    }
                }
            })
        }
    }

    /**
     * 拷贝文件。
     * @param oriPath 源文件路径
     * @param newPath 目标文件路径
     * @throws IOException 如果拷贝失败
     */
    public func copyFile(oriPath: String, newPath: String): Unit {
        File.copy(Paths.get(oriPath, []), Paths.get(newPath, []), [StandardCopyOption.REPLACE_EXISTING)]
    }

    /**
     * 清空已有文件数据。
     * @param path 文件的绝对路径及文件名
     * @return 文件描述符
     * @throws IOException 如果操作失败
     */
    public func clearFile(path: String): Int64 {
        let file = RandomAccessFile(path, "rw")
        file.setLength(0)
        return Int64(File.getAttribute(Paths.get(path, []).asString(), "basic:fd"))
    }

    /**
     * 向path写入content数据，覆盖旧数据。
     * @param path 文件的绝对路径及文件名
     * @param content 要写入的内容
     */
    public func writeFile(path: String, content: Array<UInt8>): Unit {
        try {
            let fos = FileOutputStream(path)
            try {
                fos.write(content)
            } catch (t_: Exception) {
                try {
                    fos.close()
                } catch (x2: Exception) {
                    t_.addSuppressed(x2)
                }
                throw t_
            } finally {
                fos.close()
            }
        } catch (e: IOException) {
            println("FileUtils - Failed to writeFile for " + e.message)
        }
    }

    /**
     * 向path写入数据。
     * @param path 文件的绝对路径及文件名
     * @param content 要写入的内容
     */
    public func writeData(path: String, content: Array<UInt8>): Unit {
        try {
            let raf = RandomAccessFile(path, "rw")
            try {
                raf.seek(raf.size)
                raf.write(content)
            } catch (t_: Exception) {
                try {
                    raf.close()
                } catch (x2: Exception) {
                    t_.addSuppressed(x2)
                }
                throw t_
            } finally {
                raf.close()
            }
        } catch (e: IOException) {
            println("FileUtils - Failed to writeData for " + e.message)
        }
    }

    /**
     * 判断path文件是否存在。
     * @param path 文件的绝对路径及文件名
     * @return 如果文件存在返回true，否则返回false
     */
    public func exist(path: String): Bool {
        return File(path).exists()
    }

    /**
     * 向path写入图片数据。
     * @param path 文件的绝对路径及文件名
     * @param picData 图片数据
     */
    public func writePic(path: String, picData: Array<UInt8>): Unit {
        try {
            createFile(path)
            writeFile(path, picData)
        } catch (e: IOException) {
            e.printStackTrace()
        }
    }

    /**
     * 获取path的文件大小。
     * @param path 文件的绝对路径及文件名
     * @return 文件大小，如果文件不存在返回-1
     */
    public func getFileSize(path: String): Int64 {
        let file = File(path)
        return if (file.exists()) { file.size } else { -1 }
    }

    /**
     * 同步读取路径path的文件。
     * @param path 文件的绝对路径及文件名
     * @return 文件内容的字节数组
     */
    public func readFilePic(path: String): Array<UInt8> {
        try {
            let fis = FileInputStream(path)
            try {
                let buffer = Array<UInt8>(Int64(File(path).size)) { _ => 0 }
                readFixedBufferFromInputStream(fis, buffer, 0, Int64(buffer.size))
                return buffer
            } catch (t_: Exception) {
                try {
                } catch (x2: Exception) {
                    t_.addSuppressed(x2)
                }
                throw t_
            } finally {
            }
        } catch (e: IOException) {
            println("FileUtils - readFilePicSync " + e.message)
            return Array<UInt8>(0) { _ => 0 }
        }
    }

    /**
     * 异步读取路径path的文件。
     * @param path 文件的绝对路径及文件名
     * @return 一个CompletableFuture对象，表示异步操作
     */
    public func readFilePicAsync(path: String): CompletableFuture<Array<UInt8>> {
        return CompletableFuture.supplyAsync(new Runnable { 
            func run(): Array<UInt8> {
                try {
                    let fis = FileInputStream(path)
                    try {
                        let buffer = Array<UInt8>(Int64(File(path).size)) { _ => 0 }
                        readFixedBufferFromInputStream(fis, buffer, 0, Int64(buffer.size))
                        return buffer
                    } catch (t_: Exception) {
                        try {
                        } catch (x2: Exception) {
                            t_.addSuppressed(x2)
                        }
                        throw t_
                    } finally {
                    }
                } catch (e: IOException) {
                    throw Exception()
                }
            }
        })
    }

    /**
     * 创建文件夹。
     * @param path 文件夹的绝对路径
     */
    public func createFolder(path: String): Unit {
        let folder = File(path)
        if (!folder.exists()) {
            folder.mkdirs()
        }
    }

    /**
     * 判断文件夹是否存在。
     * @param path 文件夹的绝对路径
     * @return 如果文件夹存在返回true，否则返回false
     */
    public func existFolder(path: String): Bool {
        let folder = File(path)
        return folder.exists() && folder.isDirectory()
    }

    /**
     * 将字符串转换为Uint8Array。
     * @param str 输入字符串
     * @return 对应的Uint8Array
     */
    public func stringToUint8Array(str: String): Array<UInt8> {
        return str.toArray()
    }

    /**
     * 将int转换为byte数组。
     * @param num 输入的int值
     * @return 对应的byte数组
     */
    public func intTobytes2(num: Int64): Array<UInt8> {
        return [UInt8(shr(num, 8)), UInt8(num)]
    }

    /**
     * 将Uint8Array转换为ArrayBuffer。
     * @param array 输入的Uint8Array
     * @return 对应的ArrayBuffer
     */
    public func uint8ArrayToBuffer(array: Array<UInt8>): Array<UInt8> {
        return Arrays.copyOfRange(array, 0, Int64(array.size))
    }
}
