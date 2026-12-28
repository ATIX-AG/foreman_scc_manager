import React, { Fragment } from 'react';
import PropTypes from 'prop-types';

import { sprintf, translate as __ } from 'foremanReact/common/I18n';
import {
  Card,
  CardBody,
  Content,
  ContentVariants,
  Modal,
  ModalHeader,
  ModalBody,
} from '@patternfly/react-core';

const generateRepoList = (repoNames, productName) => (
  <Fragment key={productName}>
    <Content component="li" key={productName}>
      {productName}
    </Content>
    <Content component="ul" key={repoNames}>
      {repoNames.map((repo) => (
        <Content component="li" key={repo}>
          {repo}
        </Content>
      ))}
    </Content>
  </Fragment>
);

const generateProductList = (reposToSubscribe) => (
  <Content
    key={reposToSubscribe.map((p) => p.productName)}
    component={ContentVariants.ol}
  >
    {reposToSubscribe.map((p) => generateRepoList(p.repoNames, p.productName))}
  </Content>
);

const SCCProductPickerModal = ({
  isOpen,
  onClose,
  taskId,
  reposToSubscribe,
}) => (
  <Modal
    ouiaId="scc-product-picker-modal"
    isOpen={isOpen}
    onClose={onClose}
    variant="medium"
    aria-labelledby="scc-product-picker-modal-title"
  >
    <ModalHeader
      title={__('Summary of SUSE product subscription')}
      labelId="scc-product-picker-modal-title"
    />
    <ModalBody>
      <Card ouiaId="scc-product-picker-modal-card">
        <CardBody>
          <Content key={taskId}>
            <Content
              component="p"
              ouiaId={'scc-subscription-task-message-'.concat(taskId)}
              key={'scc-subscription-task-message-'.concat(taskId)}
            >
              {__('The subscription task with id ')}
              <Content
                ouiaId={'scc-subscription-task-link-'.concat(taskId)}
                key={'scc-subscription-task-link-'.concat(taskId)}
                component={ContentVariants.a}
                target="_blank"
                href={sprintf('/foreman_tasks/tasks/%s', taskId)}
              >
                {sprintf('%s', taskId)}
              </Content>
              {__(' has started successfully.')}
            </Content>
            <Content
              component="p"
              ouiaId={'scc-subscription-import-summary-'.concat(taskId)}
              key={'scc-subscription-import-summary-'.concat(taskId)}
            >
              {__('The following products will be imported:')}
            </Content>
            {generateProductList(reposToSubscribe)}
          </Content>
        </CardBody>
      </Card>
    </ModalBody>
  </Modal>
);
SCCProductPickerModal.propTypes = {
  isOpen: PropTypes.bool,
  onClose: PropTypes.func,
  taskId: PropTypes.string,
  reposToSubscribe: PropTypes.array,
};

SCCProductPickerModal.defaultProps = {
  isOpen: false,
  onClose: () => {},
  taskId: '',
  reposToSubscribe: [],
};

export default SCCProductPickerModal;
