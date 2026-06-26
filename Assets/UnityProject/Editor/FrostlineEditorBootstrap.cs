#if UNITY_EDITOR
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;

namespace FrostlineCore.Editor
{
    public static class FrostlineEditorBootstrap
    {
        private const string ScenePath = "Assets/UnityProject/Scenes/FrostlinePlayable.unity";
        private const string PlayRequestKey = "FrostlineCore.RequestPlayOnOpen";

        static FrostlineEditorBootstrap()
        {
            EditorApplication.update += ConsumePlayRequest;
        }

        [MenuItem("霜线边关/打开可玩切片")]
        public static void OpenPlayableScene()
        {
            EditorSceneManager.OpenScene(ScenePath);
            Debug.Log("Frostline playable scene opened: " + ScenePath);
        }

        public static void OpenPlayableSceneFromCommandLine()
        {
            OpenPlayableScene();
            SessionState.SetBool(PlayRequestKey, !Application.isBatchMode);
        }

        private static void ConsumePlayRequest()
        {
            if (!SessionState.GetBool(PlayRequestKey, false))
            {
                return;
            }

            if (Application.isBatchMode)
            {
                SessionState.SetBool(PlayRequestKey, false);
                return;
            }

            if (EditorApplication.isCompiling || EditorApplication.isUpdating)
            {
                return;
            }

            if (EditorSceneManager.GetActiveScene().path != ScenePath)
            {
                return;
            }

            SessionState.SetBool(PlayRequestKey, false);
            EditorApplication.isPlaying = true;
            Debug.Log("Frostline playable scene entered play mode.");
        }
    }
}
#endif
