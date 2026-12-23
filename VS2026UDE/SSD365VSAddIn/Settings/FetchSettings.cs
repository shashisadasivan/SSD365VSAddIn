using Newtonsoft.Json;
using Newtonsoft.Json.Converters;
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace SSD365VSAddIn.Settings
{
    class FetchSettings
    {
        private static string GetSettingsFileName()
        {
            string fileName = String.Empty;

            // get the current model name
            fileName = "SSD365VSAddIn_" + Common.CommonUtil.GetCurrentModel().Name + ".json";


            return fileName;
        }

        private static bool IsDirectoryWritable(string dirPath)
        {
            if (string.IsNullOrEmpty(dirPath) || !Directory.Exists(dirPath))
            {
                return false;
            }

            try
            {
                string probeFile = Path.Combine(dirPath, ".ssd365_write_test_" + Guid.NewGuid().ToString("N"));
                using (FileStream fs = File.Create(probeFile, 1, FileOptions.DeleteOnClose))
                {
                }
                return true;
            }
            catch
            {
                return false;
            }
        }

        private static string GetUserSettingsFolder()
        {
            string userFolder = Path.Combine(
                Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),
                "SSD365VSAddIn");
            if (!Directory.Exists(userFolder))
            {
                Directory.CreateDirectory(userFolder);
            }
            return userFolder;
        }

        private static string GetAssemblyFolder()
        {
            return Path.GetDirectoryName(System.Reflection.Assembly.GetExecutingAssembly().Location);
        }

        private static string GetSettingsFolder()
        {
            string assemblyFolder = GetAssemblyFolder();
            if (IsDirectoryWritable(assemblyFolder))
            {
                return assemblyFolder;
            }
            return GetUserSettingsFolder();
        }
        private static string GetFilePath()
        {
            string fileName = GetSettingsFileName();
            string settingsFolder = GetSettingsFolder();
            var filePath = Path.Combine(settingsFolder, fileName);

            return filePath;
        }

        public static void SaveSettings(ModelSettings modelSettings)
        {
            var filePath = GetFilePath();

            JsonSerializer serializer = new JsonSerializer();
            serializer.Converters.Add(new JavaScriptDateTimeConverter());
            serializer.NullValueHandling = NullValueHandling.Ignore;
            serializer.Formatting = Formatting.Indented;

            using (var sw = new StreamWriter(filePath))
            {
                using (var jsonWriter = new JsonTextWriter(sw))
                {
                    serializer.Serialize(jsonWriter, modelSettings);
                }
            }
        }

        public static ModelSettings FindOrCreateSettings()
        {
            ModelSettings modelSettings = new ModelSettings();
            string fileName = GetSettingsFileName();
            string settingsFolder = GetSettingsFolder();
            string assemblyFolder = GetAssemblyFolder();
            var filePath = Path.Combine(settingsFolder, fileName);

            JsonSerializer serializer = new JsonSerializer();
            serializer.Converters.Add(new JavaScriptDateTimeConverter());
            serializer.NullValueHandling = NullValueHandling.Ignore;

            if (File.Exists(filePath))
            {
                // read the file
                using (var sr = new StreamReader(filePath))
                {
                    using (var jsonReader = new JsonTextReader(sr))
                    {
                        modelSettings = serializer.Deserialize<ModelSettings>(jsonReader);
                    }
                }
            }
            else if (!string.Equals(settingsFolder, assemblyFolder, StringComparison.OrdinalIgnoreCase)
                && File.Exists(Path.Combine(assemblyFolder, fileName)))
            {
                // read existing settings from the read-only assembly directory
                using (var sr = new StreamReader(Path.Combine(assemblyFolder, fileName)))
                {
                    using (var jsonReader = new JsonTextReader(sr))
                    {
                        modelSettings = serializer.Deserialize<ModelSettings>(jsonReader);
                    }
                }
            }
            else
            {
                // create the file
                using (var sw = new StreamWriter(filePath))
                {
                    using (var jsonWriter = new JsonTextWriter(sw))
                    {
                        serializer.Serialize(jsonWriter, modelSettings);
                    }
                }
            }

            return modelSettings;
        }

    }
}
