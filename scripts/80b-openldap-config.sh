#!/bin/bash
# This script requires the oc command being installed in your environment
##oc login $OPENSHIFT_API_URL -u kubeadmin -p $KUBEADMIN_PASSWORD

STUDENT_NUMBER_BEGIN=$1
STUDENT_NUMBER_END=$2

echo "Granting access to openshift for admins"
oc adm policy add-cluster-role-to-user cluster-admin proctor

echo "Granting access to openshift for $max students"

for i in `seq $STUDENT_NUMBER_BEGIN $STUDENT_NUMBER_END`
do
    echo "$i"
    echo "Creating namespace/project for student$i"
    oc new-project student$i > /dev/null 2>&1

echo "Granting full access to student$i's namespace and view access to all other namespaces"
cat << EOF | oc apply -f -
kind: RoleBinding
apiVersion: rbac.authorization.k8s.io/v1
metadata:
  name: 'student$i:admin'
  namespace: student$i
subjects:
  - kind: User
    apiGroup: rbac.authorization.k8s.io
    name: student$i
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: ClusterRole
  name: admin
EOF

echo "Granting view access for student$i to all other namespaces in the cluster"
cat << EOF | oc apply -f -
kind: ClusterRoleBinding
apiVersion: rbac.authorization.k8s.io/v1
metadata:
  name: 'student$i:view'
subjects:
  - kind: User
    apiGroup: rbac.authorization.k8s.io
    name: student$i
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: ClusterRole
  name: cluster-reader
EOF

done

echo "Finish"