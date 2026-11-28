#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QDir>
#include <QFile>
#include <QTextStream>
#include <QFontDatabase>
#include <QDateTime>
#include <QObject>
#include <QStringList>

class NoteManager : public QObject {
    Q_OBJECT
public:
    explicit NoteManager(QObject *parent = nullptr) : QObject(parent) {
        QDir dir(QCoreApplication::applicationDirPath());
        if (!dir.exists("data")) dir.mkdir("data");
        dataPath = dir.absoluteFilePath("data");
    }

    Q_INVOKABLE QStringList getNoteFiles() {
        QDir dir(dataPath);
        QStringList filters;
        filters << "*.txt";
        return dir.entryList(filters, QDir::Files);
    }

    Q_INVOKABLE QString readNote(const QString &filename) {
        QFile file(dataPath + "/" + filename);
        if (file.open(QIODevice::ReadOnly | QIODevice::Text)) {
            QTextStream in(&file);
            in.setEncoding(QStringConverter::Utf8);
            return in.readAll();
        }
        return "";
    }

    Q_INVOKABLE void saveNote(const QString &filename, const QString &content) {
        QFile file(dataPath + "/" + filename);
        if (file.open(QIODevice::WriteOnly | QIODevice::Text | QIODevice::Truncate)) {
            QTextStream out(&file);
            out.setEncoding(QStringConverter::Utf8);
            out << content;
            file.close();
        }
    }

    Q_INVOKABLE QString generateNewFileName() {
        return "note_" + QString::number(QDateTime::currentMSecsSinceEpoch()) + ".txt";
    }

    Q_INVOKABLE bool checkFont(const QString &fontName) {
        return QFontDatabase::families().contains(fontName);
    }
    
    Q_INVOKABLE void deleteNote(const QString &filename) {
        QFile file(dataPath + "/" + filename);
        if (file.exists()) {
            file.remove();
        }
    }

private:
    QString dataPath;
};

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    
    NoteManager noteManager;
    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty("noteManager", &noteManager);
    
    engine.load(QUrl(QStringLiteral("qrc:/PixelNotebook/Main.qml")));
    
    if (engine.rootObjects().isEmpty())
        return -1;

    return app.exec();
}

#include "main.moc"