for ADDON in kiali jaeger prometheus grafana
do
    echo "📦 Installing addon $ADDON"
    ADDON_URL="https://raw.githubusercontent.com/istio/istio/release-1.20/samples/addons/$ADDON.yaml"
    kubectl apply --server-side -f $ADDON_URL
done

echo "✅ All Addons installed with success!"
